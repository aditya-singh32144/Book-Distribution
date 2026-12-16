import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';

/// Debug-only showcase of every shared widget and theme component.
class DesignPreviewScreen extends ConsumerStatefulWidget {
  const DesignPreviewScreen({super.key});

  @override
  ConsumerState<DesignPreviewScreen> createState() =>
      _DesignPreviewScreenState();
}

class _DesignPreviewScreenState extends ConsumerState<DesignPreviewScreen> {
  bool _selectedChip = true;
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);
    final isHindi = currentLocale.languageCode == AppLocales.hindi.languageCode;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Design Preview'),
          actions: [
            TextButton.icon(
              onPressed: () {
                ref.read(localeProvider.notifier).setLocale(
                      isHindi ? AppLocales.english : AppLocales.hindi,
                    );
              },
              icon: const Icon(Icons.translate_rounded, size: 20),
              label: Text(isHindi ? 'EN' : 'हिन्दी'),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.homeTitle),
              Tab(text: l10n.roleDevotee),
            ],
          ),
        ),
        body: PaperBackground(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SectionHeader(
                  title: l10n.greeting(l10n.roleDevotee),
                  subtitle: AppConstants.appName,
                ),
                const SizedBox(height: 16),
                Row(
                  children: const [
                    Expanded(
                      child: BigNumberTile(
                        count: '108',
                        label: 'Total Books',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: BigNumberTile(
                        count: '18',
                        label: 'Maha Big Set',
                        accentColor: AppColors.tulsiGreen,
                      ),
                    ),
                  ],
                ),
                const HandDrawnDivider(ornament: DividerOrnament.lotus),
                const SectionHeader(
                  title: 'GoldRingAvatar & SevaCard',
                ),
                const SizedBox(height: 12),
                SevaCard(
                  child: Row(
                    children: [
                      const GoldRingAvatar(initials: 'HK', size: 58),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.appTitle,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              l10n.appSubtitle,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const GoldRingProgress(
                        progress: 0.72,
                        size: 56,
                        center: Text('72%'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Buttons & Inputs'),
                const SizedBox(height: 12),
                SevaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          labelText: l10n.phoneNumberLabel,
                          hintText: l10n.phoneNumberHint,
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      PrimaryButton(
                        label: l10n.sendOtpButton,
                        icon: Icons.send_rounded,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.greeting(l10n.roleDevotee))),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      const PrimaryButton(
                        label: 'Loading',
                        onPressed: null,
                        isLoading: true,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () {},
                        child: Text(l10n.retryButton),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Chips & Ornaments'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('Srimad Bhagavatam'),
                      selected: _selectedChip,
                      onSelected: (v) => setState(() => _selectedChip = v),
                    ),
                    const Chip(label: Text('Bhagavad-gita')),
                    const LotusOrnament(size: 26),
                    const TulsiLeafOrnament(size: 24),
                  ],
                ),
                const HandDrawnDivider(ornament: DividerOrnament.tulsi),
                EmptyState(
                  title: l10n.emptyTitle,
                  message: l10n.homeReadySubtitle,
                  actionLabel: l10n.retryButton,
                  onAction: () {},
                ),
                const SizedBox(height: 16),
                const Center(
                  child: GoldRingFrame(
                    size: 108,
                    child: AppLogo(size: 100),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (index) => setState(() => _navIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              label: l10n.homeTitle,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              label: l10n.appTitle,
            ),
          ],
        ),
      ),
    );
  }
}

