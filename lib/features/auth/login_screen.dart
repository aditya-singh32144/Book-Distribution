import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import 'data/auth_repository.dart';
import 'providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  String? _verificationId;
  int? _resendToken;
  bool _otpSent = false;
  bool _isBusy = false;
  String? _errorMessage;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  String _localizedError(AppLocalizations l10n, AuthFailureCode code) {
    return switch (code) {
      AuthFailureCode.invalidPhone => l10n.authErrorInvalidPhone,
      AuthFailureCode.invalidOtp => l10n.authErrorInvalidOtp,
      AuthFailureCode.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthFailureCode.networkError => l10n.authErrorNetwork,
      AuthFailureCode.sessionExpired => l10n.authErrorSessionExpired,
      AuthFailureCode.firebaseNotConfigured => l10n.authErrorFirebaseSetup,
      AuthFailureCode.unknown => l10n.authErrorUnknown,
    };
  }

  Future<void> _sendOtp({bool isResend = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final normalized = normalizePhoneNumber(_phoneController.text);
    if (!isValidIndianOrE164Phone(normalized)) {
      setState(() => _errorMessage = l10n.authErrorInvalidPhone);
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final repo = ref.read(authRepositoryProvider);
    await repo.sendOtp(
      phoneNumber: normalized,
      forceResendingToken: isResend ? _resendToken : null,
      onCodeSent: (verificationId, resendToken) {
        if (!mounted) return;
        setState(() {
          _verificationId = verificationId;
          _resendToken = resendToken;
          _otpSent = true;
          _isBusy = false;
        });
        _startResendTimer();
        _otpFocusNodes.first.requestFocus();
      },
      onAutoVerified: () {
        if (!mounted) return;
        setState(() => _isBusy = false);
      },
      onFailed: (failure) {
        if (!mounted) return;
        setState(() {
          _isBusy = false;
          _errorMessage = _localizedError(l10n, failure.code);
        });
      },
    );
  }

  Future<void> _verifyOtp() async {
    final l10n = AppLocalizations.of(context)!;
    final code = _otpControllers.map((c) => c.text.trim()).join();
    if (code.length != 6 || _verificationId == null) {
      setState(() => _errorMessage = l10n.authErrorInvalidOtp);
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authRepositoryProvider).verifyOtp(
            verificationId: _verificationId!,
            smsCode: code,
          );
      if (mounted) {
        setState(() => _isBusy = false);
      }
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = _localizedError(l10n, failure.code);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = l10n.authErrorUnknown;
      });
    }
  }

  void _resetToPhoneEntry() {
    _resendTimer?.cancel();
    for (final c in _otpControllers) {
      c.clear();
    }
    setState(() {
      _otpSent = false;
      _verificationId = null;
      _resendSeconds = 0;
      _errorMessage = null;
    });
  }

  void _onOtpDigitChanged(int index, String value) {
    if (value.length > 1) {
      // Handle pasted 6-digit OTP
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < 6; i++) {
        _otpControllers[i].text = i < digits.length ? digits[i] : '';
      }
      final focusIndex = digits.length.clamp(0, 5);
      _otpFocusNodes[focusIndex].requestFocus();
      return;
    }

    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final currentLocale = ref.watch(localeProvider);
    final isHindi = currentLocale.languageCode == AppLocales.hindi.languageCode;
    final formattedPhone = normalizePhoneNumber(_phoneController.text);

    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PartnerLogosHeader(
                  logoSize: 52,
                  center: TextButton.icon(
                    onPressed: () {
                      ref.read(localeProvider.notifier).setLocale(
                            isHindi ? AppLocales.english : AppLocales.hindi,
                          );
                    },
                    icon: const Icon(
                      Icons.translate_rounded,
                      size: 20,
                    ),
                    label: Text(isHindi ? 'English' : 'हिन्दी'),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: GoldRingFrame(
                    size: 120,
                    ringWidth: 2.0,
                    child: AppLogo(size: 112),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.appTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.loginSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const HandDrawnDivider(
                  ornament: DividerOrnament.lotus,
                ),
                SevaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!_otpSent) ...[
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          enabled: !_isBusy,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[\d\s+\-]'),
                            ),
                          ],
                          decoration: InputDecoration(
                            labelText: l10n.phoneNumberLabel,
                            hintText: l10n.phoneNumberHint,
                            prefixText: '+91 ',
                            prefixIcon: const Icon(
                              Icons.phone_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: l10n.sendOtpButton,
                          isLoading: _isBusy,
                          onPressed: _sendOtp,
                        ),
                      ] else ...[
                        Text(
                          l10n.otpPrompt(formattedPhone),
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (index) {
                            return SizedBox(
                              width: 44,
                              child: TextField(
                                controller: _otpControllers[index],
                                focusNode: _otpFocusNodes[index],
                                enabled: !_isBusy,
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                maxLength: 6,
                                style: textTheme.titleLarge,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  counterText: '',
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                onChanged: (v) => _onOtpDigitChanged(index, v),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label: l10n.verifyOtpButton,
                          isLoading: _isBusy,
                          onPressed: _verifyOtp,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: _isBusy ? null : _resetToPhoneEntry,
                              child: Text(l10n.changePhoneButton),
                            ),
                            TextButton(
                              onPressed: (_isBusy || _resendSeconds > 0)
                                  ? null
                                  : () => _sendOtp(isResend: true),
                              child: Text(
                                _resendSeconds > 0
                                    ? l10n.resendOtpIn(_resendSeconds)
                                    : l10n.resendOtpButton,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
