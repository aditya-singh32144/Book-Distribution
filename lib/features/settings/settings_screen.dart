import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/user_role.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../admin/data/admin_repository.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/providers/sankirtan_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameController = TextEditingController();
  final _centreNameController = TextEditingController();
  final _dailyTargetController = TextEditingController();
  final _lowStockController = TextEditingController();
  final _largeEntryController = TextEditingController();
  final _picker = ImagePicker();

  Uint8List? _newPhotoBytes;
  bool _initializedName = false;
  bool _initializedCentre = false;
  bool _eveningReminder = true;
  bool _morningReminder = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _centreNameController.dispose();
    _dailyTargetController.dispose();
    _lowStockController.dispose();
    _largeEntryController.dispose();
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
      setState(() => _newPhotoBytes = bytes);
    } catch (_) {
      // Ignore picker cancellation or platform unavailability.
    }
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.read(currentUserProvider).asData?.value;
    if (user == null) return;

    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorNameRequired)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(userRepositoryProvider).updateProfile(
            currentUser: user,
            name: trimmedName,
            photoBytes: _newPhotoBytes,
          );
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _newPhotoBytes = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileSavedMessage)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.parchmentCard,
          title: Text(l10n.logoutConfirmTitle),
          content: Text(l10n.logoutConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancelButton),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.logoutButton),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);
    final user = ref.watch(currentUserProvider).asData?.value;

    if (!_initializedName && user != null) {
      _nameController.text = user.name;
      _initializedName = true;
    }

    final centre = ref.watch(currentCentreProvider).asData?.value;
    if (!_initializedCentre && centre != null) {
      _centreNameController.text = centre.name;
      _dailyTargetController.text = centre.dailyTarget?.toString() ?? '';
      _lowStockController.text = centre.lowStockDefault.toString();
      _largeEntryController.text = centre.largeEntryThreshold.toString();
      _eveningReminder = centre.eveningReminderEnabled;
      _morningReminder = centre.morningReminderEnabled;
      _initializedCentre = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SectionHeader(title: l10n.languageSectionTitle),
              const SizedBox(height: 12),
              SevaCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _LanguageOptionTile(
                      label: l10n.languageHindi,
                      isSelected: currentLocale.languageCode ==
                          AppLocales.hindi.languageCode,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(AppLocales.hindi),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _LanguageOptionTile(
                      label: l10n.languageEnglish,
                      isSelected: currentLocale.languageCode ==
                          AppLocales.english.languageCode,
                      onTap: () => ref
                          .read(localeProvider.notifier)
                          .setLocale(AppLocales.english),
                    ),
                  ],
                ),
              ),
              if (user != null) ...[
                const HandDrawnDivider(ornament: DividerOrnament.lotus),
                SectionHeader(title: l10n.editProfileSectionTitle),
                const SizedBox(height: 12),
                SevaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _isSaving ? null : _pickPhoto,
                              child: GoldRingAvatar(
                                initials: user.initials,
                                size: 78,
                                imageProvider: _newPhotoBytes != null
                                    ? MemoryImage(_newPhotoBytes!)
                                    : (user.photoUrl != null
                                        ? NetworkImage(user.photoUrl!)
                                        : null),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _isSaving ? null : _pickPhoto,
                              icon: const Icon(
                                Icons.photo_camera_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.changePhotoLabel),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        enabled: !_isSaving,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: l10n.fullNameLabel,
                          hintText: l10n.fullNameHint,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: l10n.saveProfileButton,
                        isLoading: _isSaving,
                        onPressed: _saveProfile,
                      ),
                    ],
                  ),
                ),
              ],
              if (user != null &&
                  user.role == UserRole.admin &&
                  centre != null) ...[
                const HandDrawnDivider(ornament: DividerOrnament.lotus),
                SectionHeader(
                  title: l10n.adminSettingsTitle,
                  subtitle: '${l10n.centreCodeLabel}: ${centre.code}',
                ),
                const SizedBox(height: 12),
                SevaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _centreNameController,
                        decoration: InputDecoration(
                          labelText: l10n.centreNameLabel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _dailyTargetController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.defaultDailyTargetLabel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _lowStockController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.lowStockDefaultLabel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _largeEntryController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.largeEntryThresholdLabel,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.eveningReminderLabel),
                        value: _eveningReminder,
                        activeThumbColor: AppColors.saffronBrown,
                        onChanged: (v) => setState(() => _eveningReminder = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.morningReminderLabel),
                        value: _morningReminder,
                        activeThumbColor: AppColors.saffronBrown,
                        onChanged: (v) => setState(() => _morningReminder = v),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: l10n.saveSettingsButton,
                        onPressed: () async {
                          await ref
                              .read(adminRepositoryProvider)
                              .updateCentreSettings(
                                centreId: centre.id,
                                name: _centreNameController.text,
                                dailyTarget: int.tryParse(
                                  _dailyTargetController.text.trim(),
                                ),
                                lowStockDefault: int.tryParse(
                                      _lowStockController.text.trim(),
                                    ) ??
                                    10,
                                largeEntryThreshold: int.tryParse(
                                      _largeEntryController.text.trim(),
                                    ) ??
                                    25,
                                eveningReminderEnabled: _eveningReminder,
                                morningReminderEnabled: _morningReminder,
                              );
                          if (!context.mounted) return;
                          showSuccessFeedback(
                            context,
                            l10n.settingsSavedMessage,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const HandDrawnDivider(ornament: DividerOrnament.tulsi),
              OutlinedButton.icon(
                onPressed: _confirmLogout,
                icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                label: Text(
                  l10n.logoutButton,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
              const SizedBox(height: 20),
              const PartnerLogosFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      trailing: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: isSelected ? AppColors.saffronBrown : AppColors.secondaryText,
      ),
    );
  }
}

