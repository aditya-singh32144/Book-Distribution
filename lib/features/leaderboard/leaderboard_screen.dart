import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/domain/daily_stat.dart';
import '../sankirtan/providers/sankirtan_providers.dart';
import 'domain/leaderboard_entry.dart';

enum _LeaderboardPeriod { today, thisWeek, marathon }

enum _LeaderboardScope { devotees, teams }

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  _LeaderboardPeriod _period = _LeaderboardPeriod.today;
  _LeaderboardScope _scope = _LeaderboardScope.devotees;
  String _searchQuery = '';
  late final AnimationController _podiumController;
  late final Animation<Offset> _podiumSlide;
  late final Animation<double> _podiumFade;

  @override
  void initState() {
    super.initState();
    _podiumController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    final curved = CurvedAnimation(
      parent: _podiumController,
      curve: AppDesign.gentleCurve,
    );
    _podiumSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(curved);
    _podiumFade = curved;
    _podiumController.forward();
  }

  @override
  void dispose() {
    _podiumController.dispose();
    super.dispose();
  }

  ({String startKey, String endKey})? _resolveDateRange() {
    final nowIst = IstDateHelper.nowIst();
    final todayKey = IstDateHelper.dateKey(nowIst);

    switch (_period) {
      case _LeaderboardPeriod.today:
        return (startKey: todayKey, endKey: todayKey);
      case _LeaderboardPeriod.thisWeek:
        final weekStart = nowIst.subtract(Duration(days: nowIst.weekday - 1));
        return (
          startKey: IstDateHelper.dateKey(weekStart),
          endKey: todayKey,
        );
      case _LeaderboardPeriod.marathon:
        final marathon = ref.watch(activeMarathonProvider).asData?.value;
        if (marathon == null ||
            marathon.startDateKey.isEmpty ||
            marathon.endDateKey.isEmpty) {
          return null;
        }
        return (
          startKey: marathon.startDateKey,
          endKey: marathon.endDateKey,
        );
    }
  }

  void _showBreakdownSheet(LeaderboardEntry entry) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.parchmentCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: entry.name,
                subtitle: '${l10n.breakdownTitle} • ${entry.books}',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _BreakdownCell(label: l10n.sbShortLabel, value: entry.sb),
                  const SizedBox(width: 8),
                  _BreakdownCell(label: l10n.kbShortLabel, value: entry.kb),
                  const SizedBox(width: 8),
                  _BreakdownCell(label: l10n.bgShortLabel, value: entry.bg),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _BreakdownCell(
                    label: l10n.categoryMedium,
                    value: entry.medium,
                  ),
                  const SizedBox(width: 8),
                  _BreakdownCell(
                    label: l10n.categorySmall,
                    value: entry.small,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = ref.watch(currentUserProvider).asData?.value;
    final users = ref.watch(centreUsersProvider).asData?.value ?? const [];
    final range = _resolveDateRange();
    final AsyncValue<List<DailyStat>>? statsAsync =
        range != null ? ref.watch(rangeStatsProvider(range)) : null;
    final stats = statsAsync?.asData?.value ?? const <DailyStat>[];

    final allEntries = range == null
        ? const <LeaderboardEntry>[]
        : (_scope == _LeaderboardScope.devotees
            ? LeaderboardAggregator.buildDevoteeBoard(
                users: users,
                stats: stats,
              )
            : LeaderboardAggregator.buildTeamBoard(
                users: users,
                stats: stats,
              ));

    final top3 = allEntries.take(3).toList();
    final remaining = allEntries.length > 3
        ? allEntries.sublist(3)
        : const <LeaderboardEntry>[];
    final topBooks = allEntries.isNotEmpty ? allEntries.first.books : 0;

    final q = _searchQuery.trim().toLowerCase();
    final filteredRemaining = q.isEmpty
        ? remaining
        : remaining
            .where((e) => e.name.toLowerCase().contains(q))
            .toList();

    LeaderboardEntry? myEntry;
    if (currentUser != null && _scope == _LeaderboardScope.devotees) {
      final idx = allEntries.indexWhere((e) => e.id == currentUser.uid);
      if (idx != -1) myEntry = allEntries[idx];
    } else if (currentUser?.teamId != null && _scope == _LeaderboardScope.teams) {
      final idx = allEntries.indexWhere((e) => e.id == currentUser!.teamId);
      if (idx != -1) myEntry = allEntries[idx];
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const LotusOrnament(size: 22, color: AppColors.saffronBrown),
            const SizedBox(width: 8),
            Text(l10n.leaderboardTitle),
          ],
        ),
      ),
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 8,
                              children: [
                                ChoiceChip(
                                  label: Text(l10n.periodToday),
                                  selected:
                                      _period == _LeaderboardPeriod.today,
                                  onSelected: (_) => setState(
                                    () => _period = _LeaderboardPeriod.today,
                                  ),
                                ),
                                ChoiceChip(
                                  label: Text(l10n.periodThisWeek),
                                  selected:
                                      _period == _LeaderboardPeriod.thisWeek,
                                  onSelected: (_) => setState(
                                    () => _period = _LeaderboardPeriod.thisWeek,
                                  ),
                                ),
                                ChoiceChip(
                                  label: Text(l10n.periodMarathon),
                                  selected:
                                      _period == _LeaderboardPeriod.marathon,
                                  onSelected: (_) => setState(
                                    () => _period = _LeaderboardPeriod.marathon,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                ChoiceChip(
                                  label: Text(l10n.scopeDevotees),
                                  selected:
                                      _scope == _LeaderboardScope.devotees,
                                  onSelected: (_) => setState(
                                    () => _scope = _LeaderboardScope.devotees,
                                  ),
                                ),
                                ChoiceChip(
                                  label: Text(l10n.scopeTeams),
                                  selected: _scope == _LeaderboardScope.teams,
                                  onSelected: (_) => setState(
                                    () => _scope = _LeaderboardScope.teams,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_period == _LeaderboardPeriod.marathon && range == null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: EmptyState(
                            message: l10n.noActiveMarathonMessage,
                          ),
                        ),
                      )
                    else if (statsAsync?.isLoading ?? false)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                      )
                    else if (allEntries.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: EmptyState(
                            message: _scope == _LeaderboardScope.teams
                                ? l10n.noTeamsConfiguredMessage
                                : l10n.emptyTitle,
                          ),
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: FadeTransition(
                            opacity: _podiumFade,
                            child: SlideTransition(
                              position: _podiumSlide,
                              child: _PodiumSection(
                                top3: top3,
                                onTapEntry: _showBreakdownSheet,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                          child: SevaCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SectionHeader(
                                  title: _scope == _LeaderboardScope.devotees
                                      ? l10n.allDevoteesHeader(allEntries.length)
                                      : l10n.allTeamsHeader(allEntries.length),
                                ),
                                if (remaining.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  TextField(
                                    onChanged: (v) =>
                                        setState(() => _searchQuery = v),
                                    decoration: InputDecoration(
                                      hintText: l10n.searchDevoteeHint,
                                      prefixIcon:
                                          const Icon(Icons.search_rounded),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverList.builder(
                        itemCount: filteredRemaining.length,
                        itemBuilder: (context, index) {
                          final entry = filteredRemaining[index];
                          final progress = topBooks > 0
                              ? (entry.books / topBooks).clamp(0.0, 1.0)
                              : 0.0;
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: _LeaderboardRowCard(
                              entry: entry,
                              progress: progress,
                              isHighlighted: entry.id == myEntry?.id,
                              onTap: () => _showBreakdownSheet(entry),
                            ),
                          );
                        },
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                          child: Text(
                            l10n.sevaPricelessFooter,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.secondaryText,
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (myEntry != null)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  decoration: BoxDecoration(
                    color: AppColors.parchmentCard,
                    border: const Border(
                      top: BorderSide(
                        color: AppColors.brassBorder,
                        width: AppDesign.borderWidth,
                      ),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.warmShadow,
                        blurRadius: 8,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.myRankLabel,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.saffronBrown,
                            ),
                      ),
                      const SizedBox(height: 4),
                      _LeaderboardRowCard(
                        entry: myEntry,
                        progress: topBooks > 0
                            ? (myEntry.books / topBooks).clamp(0.0, 1.0)
                            : 0.0,
                        isHighlighted: true,
                        onTap: () => _showBreakdownSheet(myEntry!),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodiumSection extends StatelessWidget {
  const _PodiumSection({
    required this.top3,
    required this.onTapEntry,
  });

  final List<LeaderboardEntry> top3;
  final ValueChanged<LeaderboardEntry> onTapEntry;

  static const Color _silverRing = Color(0xFFB8B2A7);
  static const Color _bronzeRing = Color(0xFFB9693A);

  @override
  Widget build(BuildContext context) {
    final first = top3.isNotEmpty ? top3[0] : null;
    final second = top3.length > 1 ? top3[1] : null;
    final third = top3.length > 2 ? top3[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: second != null
              ? _PodiumColumn(
                  entry: second,
                  position: 2,
                  ringColor: _silverRing,
                  blockHeight: 74,
                  showCrown: false,
                  onTap: () => onTapEntry(second),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: first != null
              ? _PodiumColumn(
                  entry: first,
                  position: 1,
                  ringColor: AppColors.gold,
                  blockHeight: 102,
                  showCrown: true,
                  onTap: () => onTapEntry(first),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: third != null
              ? _PodiumColumn(
                  entry: third,
                  position: 3,
                  ringColor: _bronzeRing,
                  blockHeight: 60,
                  showCrown: false,
                  onTap: () => onTapEntry(third),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.entry,
    required this.position,
    required this.ringColor,
    required this.blockHeight,
    required this.showCrown,
    required this.onTap,
  });

  final LeaderboardEntry entry;
  final int position;
  final Color ringColor;
  final double blockHeight;
  final bool showCrown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showCrown) ...[
            const CustomPaint(
              size: Size(28, 18),
              painter: _GoldCrownPainter(),
            ),
            const SizedBox(height: 4),
          ],
          GoldRingFrame(
            size: showCrown ? 68 : 56,
            ringWidth: 2.5,
            ringColor: ringColor,
            child: GoldRingAvatar(
              initials: entry.initials,
              imageProvider: entry.photoUrl != null
                  ? NetworkImage(entry.photoUrl!)
                  : null,
              size: showCrown ? 62 : 50,
              showGoldRing: false,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.woodBrownText,
            ),
          ),
          Text(
            '${entry.books}',
            style: textTheme.titleMedium?.copyWith(
              color: AppColors.saffronBrown,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: blockHeight,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.parchmentCard,
                  AppColors.saffronBrown.withValues(
                    alpha: position == 1 ? 0.22 : 0.12,
                  ),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
              border: Border.all(
                color: AppColors.brassBorder,
                width: AppDesign.borderWidth,
              ),
            ),
            child: Text(
              '$position',
              style: textTheme.displaySmall?.copyWith(
                color: AppColors.saffronBrown,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldCrownPainter extends CustomPainter {
  const _GoldCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.1, h * 0.85)
      ..lineTo(w * 0.16, h * 0.30)
      ..lineTo(w * 0.36, h * 0.58)
      ..lineTo(w * 0.50, h * 0.14)
      ..lineTo(w * 0.64, h * 0.58)
      ..lineTo(w * 0.84, h * 0.30)
      ..lineTo(w * 0.90, h * 0.85)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GoldCrownPainter oldDelegate) => false;
}

class _LeaderboardRowCard extends StatelessWidget {
  const _LeaderboardRowCard({
    required this.entry,
    required this.progress,
    required this.isHighlighted,
    required this.onTap,
  });

  final LeaderboardEntry entry;
  final double progress;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppColors.saffronBrown.withValues(alpha: 0.10)
            : AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppDesign.cardRadius),
        border: Border.all(
          color: isHighlighted ? AppColors.saffronBrown : AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDesign.cardRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '${entry.rank}',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.saffronBrown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              GoldRingAvatar(
                initials: entry.initials,
                imageProvider: entry.photoUrl != null
                    ? NetworkImage(entry.photoUrl!)
                    : null,
                size: 40,
                showGoldRing: false,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.woodBrownText,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: AppColors.creamBackground,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.saffronBrown,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${entry.books}',
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.saffronBrown,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownCell extends StatelessWidget {
  const _BreakdownCell({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.creamBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.brassBorder.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.saffronBrown,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

