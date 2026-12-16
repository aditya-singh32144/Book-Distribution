import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import 'data/user_repository.dart';
import 'domain/centre.dart';
import 'providers/auth_providers.dart';

enum _CentreSetupMode { join, create }

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _centreCodeController = TextEditingController();
  final _centreNameController = TextEditingController();
  final _picker = ImagePicker();

  _CentreSetupMode _mode = _CentreSetupMode.join;
  Uint8List? _photoBytes;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _centreCodeController.dispose();
    _centreNameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _photoBytes = bytes);
    } catch (_) {
      // Ignore picker cancellation or platform unavailability.
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.read(authStateProvider).asData?.value;
    if (session == null) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = l10n.errorNameRequired);
      return;
    }

    if (_mode == _CentreSetupMode.join) {
      final code = _centreCodeController.text.trim().toUpperCase();
      if (code.length != Centre.codeLength) {
        setState(() => _errorMessage = l10n.errorCentreCodeInvalid);
        return;
      }
    } else {
      if (_centreNameController.text.trim().isEmpty) {
        setState(() => _errorMessage = l10n.errorCentreNameRequired);
        return;
      }
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final userRepo = ref.read(userRepositoryProvider);
    try {
      if (_mode == _CentreSetupMode.join) {
        await userRepo.joinCentreAsDevotee(
          uid: session.uid,
          phone: session.phone,
          name: name,
          centreCode: _centreCodeController.text,
          photoBytes: _photoBytes,
        );
      } else {
        await userRepo.createCentreAndAdmin(
          uid: session.uid,
          phone: session.phone,
          name: name,
          centreName: _centreNameController.text,
          photoBytes: _photoBytes,
        );
      }
      if (mounted) {
        setState(() => _isSaving = false);
      }
    } on UserFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = e.code == UserFailureCode.centreNotFound
            ? l10n.errorCentreNotFound
            : l10n.errorGeneric;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = l10n.errorGeneric;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final initials = _nameController.text.trim().isEmpty
        ? '?'
        : _nameController.text.trim()[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileSetupTitle),
        actions: [
          IconButton(
            tooltip: l10n.logoutButton,
            onPressed: _isSaving
                ? null
                : () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: PaperBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.profileSetupSubtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _isSaving ? null : _pickPhoto,
                        child: GoldRingAvatar(
                          initials: initials,
                          size: 88,
                          imageProvider: _photoBytes != null
                              ? MemoryImage(_photoBytes!)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: _isSaving ? null : _pickPhoto,
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: Text(
                          _photoBytes == null
                              ? l10n.photoOptionalLabel
                              : l10n.changePhotoLabel,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SevaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameController,
                        enabled: !_isSaving,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: l10n.fullNameLabel,
                          hintText: l10n.fullNameHint,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                      const HandDrawnDivider(ornament: DividerOrnament.lotus),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.joinCentreOption),
                            selected: _mode == _CentreSetupMode.join,
                            onSelected: _isSaving
                                ? null
                                : (_) => setState(() {
                                      _mode = _CentreSetupMode.join;
                                      _errorMessage = null;
                                    }),
                          ),
                          ChoiceChip(
                            label: Text(l10n.createCentreOption),
                            selected: _mode == _CentreSetupMode.create,
                            onSelected: _isSaving
                                ? null
                                : (_) => setState(() {
                                      _mode = _CentreSetupMode.create;
                                      _errorMessage = null;
                                    }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_mode == _CentreSetupMode.join)
                        TextField(
                          controller: _centreCodeController,
                          enabled: !_isSaving,
                          maxLength: Centre.codeLength,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: l10n.centreCodeLabel,
                            hintText: l10n.centreCodeHint,
                            counterText: '',
                            prefixIcon: const Icon(Icons.key_outlined),
                          ),
                        )
                      else
                        TextField(
                          controller: _centreNameController,
                          enabled: !_isSaving,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: l10n.centreNameLabel,
                            hintText: l10n.centreNameHint,
                            prefixIcon: const Icon(Icons.temple_hindu_outlined),
                          ),
                        ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 14),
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
                      const SizedBox(height: 18),
                      PrimaryButton(
                        label: l10n.completeSetupButton,
                        isLoading: _isSaving,
                        onPressed: _submit,
                      ),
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

