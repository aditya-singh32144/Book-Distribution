import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../announcements/widgets/inbox_bell_button.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/domain/book_issue.dart';
import '../sankirtan/domain/daily_stat.dart';
import '../sankirtan/domain/distribution_entry.dart';
import '../sankirtan/providers/sankirtan_providers.dart';
import 'domain/milestone_badges.dart';

class DevoteeHomeScreen extends ConsumerWidget {
  const DevoteeHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(currentUserProvider).asData?.value;
    final centre = ref.watch(currentCentreProvider).asData?.value;
    final entriesWithSync =
        ref.watch(devoteeEntriesWithPendingProvider).asData?.value ?? const [];
    final issues = ref.watch(devoteeIssuesProvider).asData?.value ?? const [];
    final leaderboard =
        ref.watch(todayLeaderboardProvider).asData?.value ?? const [];

    final displayName =
        (user?.name.isNotEmpty ?? false) ? user!.name : l10n.roleDevotee;

    final nowIst = IstDateHelper.nowIst();
    final todayKey = IstDateHelper.dateKey(nowIst);
    // Start of current IST week (Monday 00:00)
    final weekStartIst = nowIst.subtract(Duration(days: nowIst.weekday - 1));
    final weekStartKey = IstDateHelper.dateKey(weekStartIst);

    var todayBooks = 0;
    var weekBooks = 0;
    var marathonBooks = 0;
    var soldUnits = 0;

    for (final item in entriesWithSync) {
      final e = item.entry;
      if (e.status != EntryStatus.valid) continue;
      marathonBooks += e.books;
      soldUnits += e.qty;
      if (e.dateKey == todayKey) {
        todayBooks += e.books;
      }
      if (e.dateKey.compareTo(weekStartKey) >= 0 &&
          e.dateKey.compareTo(todayKey) <= 0) {
        weekBooks += e.books;
      }
    }

    var issuedToMe = 0;
    var balanceWithMe = 0;
    for (final issue in issues) {
      issuedToMe += issue.qtyIssued;
      if (issue.status == IssueStatus.open) {
        balanceWithMe += issue.qtyPending;
      }
    }

    int? myRank;
    if (user != null) {
      final idx = leaderboard.indexWhere((s) => s.devoteeId == user.uid);
      if (idx != -1) myRank = idx + 1;
    }

    final dailyTarget = centre?.dailyTarget;
    final hasTarget = dailyTarget != null && dailyTarget > 0;
    final ringProgress =
        hasTarget ? (todayBooks / dailyTarget).clamp(0.0, 1.0) : 1.0;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const LotusOrnament(size: 22, color: AppColors.saffronBrown),
            const SizedBox(width: 8),
            Text(l10n.homeTitle),
          ],
        ),
        actions: [
          const InboxBellButton(),
          IconButton(
            tooltip: l10n.myEntriesTitle,
            onPressed: () => context.push(AppRoutes.myEntries),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.greeting(displayName),
                          style: textTheme.headlineMedium,
                        ),
                        if (MilestoneHelper.earnedMilestones(marathonBooks)
                            .isNotEmpty) ...[
                          const SizedBox(height: 6),
                          MilestoneLotusBadges(lifetimeBooks: marathonBooks),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: Column(
                  children: [
                    GoldRingProgress(
                      progress: ringProgress,
                      size: 148,
                      strokeWidth: 4.5,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$todayBooks',
                            style: textTheme.displayMedium?.copyWith(
                              color: AppColors.saffronBrown,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.todayLabel,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (hasTarget) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.dailyTargetProgress(todayBooks, dailyTarget),
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: ActionChip(
                  avatar: const Icon(
                    Icons.emoji_events_outlined,
                    size: 18,
                    color: AppColors.saffronBrown,
                  ),
                  label: Text(
                    myRank != null
                        ? l10n.rankChipLabel(myRank)
                        : l10n.rankUnrankedLabel,
                  ),
                  onPressed: () => context.push(AppRoutes.leaderboard),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: BigNumberTile(
                      count: '$todayBooks',
                      label: l10n.todayLabel,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BigNumberTile(
                      count: '$weekBooks',
                      label: l10n.thisWeekLabel,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BigNumberTile(
                      count: '$marathonBooks',
                      label: l10n.marathonTotalLabel,
                      accentColor: AppColors.tulsiGreen,
                    ),
                  ),
                ],
              ),
              const _ActiveMarathonCard(),
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              SectionHeader(
                title: l10n.myBooksTitle,
                trailing: TextButton(
                  onPressed: () => context.push(AppRoutes.myEntries),
                  child: Text(l10n.myEntriesTitle),
                ),
              ),
              const SizedBox(height: 10),
              SevaCard(
                child: Row(
                  children: [
                    _MyBooksColumn(
                      label: l10n.issuedToMeLabel,
                      value: '$issuedToMe',
                    ),
                    _MyBooksColumn(
                      label: l10n.soldByMeLabel,
                      value: '$soldUnits',
                      color: AppColors.tulsiGreen,
                    ),
                    _MyBooksColumn(
                      label: l10n.balanceWithMeLabel,
                      value: '$balanceWithMe',
                      color: AppColors.saffronBrown,
                    ),
                  ],
                ),
              ),
              const HandDrawnDivider(ornament: DividerOrnament.tulsi),
              SevaCard(
                child: Text(
                  "'Books are the Bṛhat Mṛdaṅga.' - His Divine Grace A.C. Bhaktivedanta Swami Śrīla Prabhupāda.",
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppColors.woodBrownText,
                  ),
                ),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.designPreview),
                  icon: const Icon(Icons.palette_outlined),
                  label: const Text('Design Preview'),
                ),
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.saffronBrown,
        foregroundColor: AppColors.parchmentCard,
        onPressed: () => context.push(AppRoutes.addEntry),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addEntryFab),
      ),
    );
  }
}

class _ActiveMarathonCard extends ConsumerWidget {
  const _ActiveMarathonCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final marathon = ref.watch(activeMarathonProvider).asData?.value;
    if (marathon == null) return const SizedBox.shrink();

    final stats = ref
            .watch(
              rangeStatsProvider((
                startKey: marathon.startDateKey,
                endKey: marathon.endDateKey,
              )),
            )
            .asData
            ?.value ??
        const <DailyStat>[];
    final total = stats.fold<int>(0, (sum, s) => sum + s.books);
    final target = marathon.centreTarget;
    final progress = (target != null && target > 0)
        ? (total / target).clamp(0.0, 1.0)
        : null;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SevaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: marathon.name,
              subtitle: marathon.isEnded()
                  ? l10n.marathonCompleteTitle
                  : l10n.daysRemainingLabel(marathon.daysRemaining()),
            ),
            if (progress != null) ...[
              const SizedBox(height: 8),
              Text(l10n.dailyTargetProgress(total, target!)),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: AppColors.creamBackground,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.saffronBrown,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MyBooksColumn extends StatelessWidget {
  const _MyBooksColumn({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color ?? AppColors.woodBrownText,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

