import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/book_counting.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../admin/devotees_tab.dart';
import '../announcements/widgets/inbox_bell_button.dart';
import '../auth/providers/auth_providers.dart';
import '../reports/reports_tab.dart';
import '../sankirtan/domain/book_issue.dart';
import '../sankirtan/domain/distribution_entry.dart';
import '../sankirtan/providers/sankirtan_providers.dart';
import '../stock/issue_return_tab.dart';
import '../stock/stock_tab.dart';

class TeamLeaderHomeScreen extends ConsumerStatefulWidget {
  const TeamLeaderHomeScreen({super.key});

  @override
  ConsumerState<TeamLeaderHomeScreen> createState() =>
      _TeamLeaderHomeScreenState();
}

class _TeamLeaderHomeScreenState extends ConsumerState<TeamLeaderHomeScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(currentUserProvider).asData?.value;
    final displayName =
        (user?.name.isNotEmpty ?? false) ? user!.name : l10n.roleTeamLeader;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const LotusOrnament(size: 22, color: AppColors.saffronBrown),
            const SizedBox(width: 8),
            Text(
              _tabIndex == 0 ? l10n.homeTitle : l10n.teamIssuesTabTitle,
            ),
          ],
        ),
        actions: [
          const InboxBellButton(),
          IconButton(
            tooltip: l10n.entryReviewTitle,
            onPressed: () => context.push(AppRoutes.entryReview),
            icon: const Icon(Icons.fact_check_outlined),
          ),
          IconButton(
            tooltip: l10n.leaderboardTitle,
            onPressed: () => context.push(AppRoutes.leaderboard),
            icon: const Icon(Icons.emoji_events_outlined),
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          PaperBackground(
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      GoldRingAvatar(
                        initials: user?.initials ?? '?',
                        imageProvider: user?.photoUrl != null
                            ? NetworkImage(user!.photoUrl!)
                            : null,
                        size: 54,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.greeting(displayName),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ],
                  ),
                  const HandDrawnDivider(ornament: DividerOrnament.tulsi),
                  SevaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          title: l10n.roleTeamLeader,
                          subtitle: l10n.appSubtitle,
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          label: l10n.entryReviewTitle,
                          icon: Icons.fact_check_outlined,
                          onPressed: () => context.push(AppRoutes.entryReview),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const IssueReturnTab(readOnlyTeamLeader: true),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: l10n.homeTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.assignment_ind_outlined),
            label: l10n.teamIssuesTabTitle,
          ),
        ],
      ),
    );
  }
}

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titles = [
      l10n.homeTitle,
      l10n.stockTabTitle,
      l10n.issueReturnTabTitle,
      l10n.devoteesTabTitle,
      l10n.reportsTabTitle,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const LotusOrnament(size: 22, color: AppColors.saffronBrown),
            const SizedBox(width: 8),
            Text(titles[_tabIndex]),
          ],
        ),
        actions: [
          const InboxBellButton(),
          IconButton(
            tooltip: l10n.entryReviewTitle,
            onPressed: () => context.push(AppRoutes.entryReview),
            icon: const Icon(Icons.fact_check_outlined),
          ),
          IconButton(
            tooltip: l10n.leaderboardTitle,
            onPressed: () => context.push(AppRoutes.leaderboard),
            icon: const Icon(Icons.emoji_events_outlined),
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _AdminDashboard(
            onOpenReports: () => setState(() => _tabIndex = 4),
          ),
          const StockTab(),
          const IssueReturnTab(),
          const DevoteesTab(),
          const ReportsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: l10n.homeTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            label: l10n.stockTabTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.swap_horiz_rounded),
            label: l10n.issueReturnTabTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline_rounded),
            label: l10n.devoteesTabTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.summarize_outlined),
            label: l10n.reportsTabTitle,
          ),
        ],
      ),
    );
  }
}

class _AdminDashboard extends ConsumerWidget {
  const _AdminDashboard({required this.onOpenReports});

  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final localeCode = Localizations.localeOf(context).languageCode;
    final user = ref.watch(currentUserProvider).asData?.value;
    final centre = ref.watch(currentCentreProvider).asData?.value;
    final entries = ref.watch(centreEntriesProvider).asData?.value ?? const [];
    final stock = ref.watch(centreStockProvider).asData?.value ?? const [];
    final catalog = ref.watch(centreCatalogProvider).asData?.value ?? const [];
    final openIssues = ref.watch(openIssuesProvider).asData?.value ?? const [];
    final users = ref.watch(centreUsersProvider).asData?.value ?? const [];
    final todayLeaderboard =
        ref.watch(todayLeaderboardProvider).asData?.value ?? const [];

    final displayName =
        (user?.name.isNotEmpty ?? false) ? user!.name : l10n.roleAdmin;
    final todayKey = IstDateHelper.dateKey(DateTime.now());

    var maha = 0;
    var big = 0;
    var medium = 0;
    var small = 0;
    final activeToday = <String>{};
    final largeThreshold = centre?.largeEntryThreshold ?? 25;
    final largeAlerts = <DistributionEntry>[];

    for (final e in entries) {
      if (e.status != EntryStatus.valid || e.dateKey != todayKey) continue;
      activeToday.add(e.devoteeId);
      if (e.books >= largeThreshold) {
        largeAlerts.add(e);
      }
      switch (e.category) {
        case BookCategory.mahaBig:
          maha += e.books;
        case BookCategory.big:
          big += e.books;
        case BookCategory.medium:
          medium += e.books;
        case BookCategory.small:
          small += e.books;
      }
    }

    final totalBooks = maha + big + medium + small;
    final lowThreshold = centre?.lowStockDefault ?? 10;
    final lowStockItems =
        stock.where((s) => s.available <= lowThreshold).toList();
    final catalogMap = {for (final b in catalog) b.id: b};
    final userMap = {for (final u in users) u.uid: u.name};
    final top3 = todayLeaderboard.take(3).toList();

    return PaperBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                GoldRingAvatar(
                  initials: user?.initials ?? '?',
                  imageProvider: user?.photoUrl != null
                      ? NetworkImage(user!.photoUrl!)
                      : null,
                  size: 54,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l10n.greeting(displayName),
                    style: textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: l10n.createTodaysReportButton,
              icon: Icons.summarize_outlined,
              onPressed: onOpenReports,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: BigNumberTile(
                    count: '$totalBooks',
                    label: l10n.todayLabel,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BigNumberTile(
                    count: '${activeToday.length}',
                    label: l10n.activeDevoteesCountLabel,
                    accentColor: AppColors.tulsiGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: BigNumberTile(
                    count: '$maha',
                    label: l10n.categoryMahaBig,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BigNumberTile(
                    count: '$big',
                    label: l10n.categoryBig,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BigNumberTile(
                    count: '$medium',
                    label: l10n.categoryMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BigNumberTile(
                    count: '$small',
                    label: l10n.categorySmall,
                  ),
                ),
              ],
            ),
            if (top3.isNotEmpty) ...[
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              SectionHeader(
                title: l10n.top3Title,
                trailing: TextButton(
                  onPressed: () => context.push(AppRoutes.leaderboard),
                  child: Text(l10n.openLeaderboardButton),
                ),
              ),
              const SizedBox(height: 8),
              SevaCard(
                onTap: () => context.push(AppRoutes.leaderboard),
                child: Row(
                  children: top3.asMap().entries.map((entry) {
                    final rank = entry.key + 1;
                    final stat = entry.value;
                    return Expanded(
                      child: Column(
                        children: [
                          Text(
                            '#$rank',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.saffronBrown,
                            ),
                          ),
                          Text(
                            stat.devoteeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall,
                          ),
                          Text(
                            '${stat.books}',
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.saffronBrown,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const HandDrawnDivider(ornament: DividerOrnament.tulsi),
            SectionHeader(
              title: l10n.alertsTitle,
              trailing: TextButton(
                onPressed: () => context.push(AppRoutes.entryReview),
                child: Text(l10n.entryReviewTitle),
              ),
            ),
            const SizedBox(height: 8),
            if (lowStockItems.isEmpty &&
                largeAlerts.isEmpty &&
                openIssues.isEmpty)
              SevaCard(
                child: Text(
                  l10n.noAlertsMessage,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
              )
            else
              SevaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...lowStockItems.take(3).map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 18,
                                  color: AppColors.roseAccent,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.lowStockAlert(
                                      catalogMap[s.bookId]
                                              ?.displayNameForLocale(
                                            localeCode,
                                          ) ??
                                          s.bookId,
                                      s.available,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ...largeAlerts.take(3).map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.trending_up_rounded,
                                  size: 18,
                                  color: AppColors.saffronBrown,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.largeEntryAlert(
                                      e.devoteeName,
                                      e.books,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ...openIssues
                        .where((i) => i.status == IssueStatus.open)
                        .take(3)
                        .map(
                          (i) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.assignment_late_outlined,
                                  size: 18,
                                  color: AppColors.secondaryText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.openIssueAlert(
                                      userMap[i.devoteeId] ?? i.devoteeId,
                                      i.qtyPending,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            if (user != null) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.marathons),
                icon: const Icon(Icons.flag_outlined),
                label: Text(l10n.marathonTitle),
              ),
              const SizedBox(height: 14),
              _AdminSeedActions(centreId: user.centreId),
            ],
            if (kDebugMode) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.designPreview),
                icon: const Icon(Icons.palette_outlined),
                label: const Text('Design Preview'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdminSeedActions extends ConsumerStatefulWidget {
  const _AdminSeedActions({required this.centreId});

  final String centreId;

  @override
  ConsumerState<_AdminSeedActions> createState() => _AdminSeedActionsState();
}

class _AdminSeedActionsState extends ConsumerState<_AdminSeedActions> {
  bool _isBusy = false;

  Future<void> _loadCatalog() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isBusy = true);
    try {
      final count = await ref
          .read(catalogRepositoryProvider)
          .seedCatalog(widget.centreId);
      if (!mounted) return;
      showSuccessFeedback(context, l10n.catalogLoadedMessage(count));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _loadDemoData() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isBusy = true);
    try {
      await ref
          .read(demoDataSeederProvider)
          .seedDemoData(centreId: widget.centreId);
      if (!mounted) return;
      showSuccessFeedback(context, l10n.demoDataLoadedMessage);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SevaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.loadCatalogButton,
            icon: Icons.library_books_outlined,
            isLoading: _isBusy,
            onPressed: _loadCatalog,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isBusy ? null : _loadDemoData,
            icon: const Icon(Icons.science_outlined),
            label: Text(l10n.loadDemoDataButton),
          ),
        ],
      ),
    );
  }
}
