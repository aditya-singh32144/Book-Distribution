import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/providers/auth_providers.dart';
import '../leaderboard/domain/leaderboard_entry.dart';
import '../sankirtan/domain/daily_stat.dart';
import '../sankirtan/domain/marathon.dart';
import '../sankirtan/providers/sankirtan_providers.dart';

class MarathonScreen extends ConsumerStatefulWidget {
  const MarathonScreen({super.key});

  @override
  ConsumerState<MarathonScreen> createState() => _MarathonScreenState();
}

class _MarathonScreenState extends ConsumerState<MarathonScreen> {
  Future<void> _openCreateDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.read(currentUserProvider).asData?.value;
    if (admin == null) return;

    final nameCtrl = TextEditingController();
    final centreTargetCtrl = TextEditingController();
    final devoteeTargetCtrl = TextEditingController();
    final nowIst = IstDateHelper.nowIst();
    var range = DateTimeRange(
      start: DateTime.utc(nowIst.year, nowIst.month, nowIst.day),
      end: DateTime.utc(nowIst.year, nowIst.month, nowIst.day)
          .add(const Duration(days: 30)),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            return AlertDialog(
              backgroundColor: AppColors.parchmentCard,
              title: Text(l10n.createMarathonButton),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.marathonNameLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: ctx,
                          initialDateRange: range,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setDlgState(() => range = picked);
                        }
                      },
                      icon: const Icon(Icons.date_range_outlined),
                      label: Text(
                        '${DateFormat('dd MMM').format(range.start)} - ${DateFormat('dd MMM yyyy').format(range.end)}',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: centreTargetCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.centreTargetOptionalLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: devoteeTargetCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.perDevoteeTargetOptionalLabel,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.cancelButton),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    await ref.read(marathonRepositoryProvider).createMarathon(
                          centreId: admin.centreId,
                          name: nameCtrl.text,
                          startDateKey:
                              DateFormat('yyyy-MM-dd').format(range.start),
                          endDateKey:
                              DateFormat('yyyy-MM-dd').format(range.end),
                          centreTarget:
                              int.tryParse(centreTargetCtrl.text.trim()),
                          perDevoteeTarget:
                              int.tryParse(devoteeTargetCtrl.text.trim()),
                        );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: Text(l10n.confirmButton),
                ),
              ],
            );
          },
        );
      },
    );
    nameCtrl.dispose();
    centreTargetCtrl.dispose();
    devoteeTargetCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final marathon = ref.watch(activeMarathonProvider).asData?.value;
    final users = ref.watch(centreUsersProvider).asData?.value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.marathonTitle)),
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PrimaryButton(
                label: l10n.createMarathonButton,
                icon: Icons.flag_outlined,
                onPressed: _openCreateDialog,
              ),
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              if (marathon == null)
                EmptyState(message: l10n.noActiveMarathonMessage)
              else
                _ActiveMarathonDetail(
                  marathon: marathon,
                  usersCount: users.length,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveMarathonDetail extends ConsumerWidget {
  const _ActiveMarathonDetail({
    required this.marathon,
    required this.usersCount,
  });

  final Marathon marathon;
  final int usersCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final users = ref.watch(centreUsersProvider).asData?.value ?? const [];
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

    final board = LeaderboardAggregator.buildDevoteeBoard(
      users: users,
      stats: stats,
    );
    final totalBooks = board.fold<int>(0, (sum, e) => sum + e.books);
    final top3 = board.take(3).toList();
    final daysLeft = marathon.daysRemaining();
    final ended = marathon.isEnded();
    final target = marathon.centreTarget;
    final progress = (target != null && target > 0)
        ? (totalBooks / target).clamp(0.0, 1.0)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SevaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: marathon.name,
                subtitle: '${marathon.startDateKey} → ${marathon.endDateKey}',
              ),
              const SizedBox(height: 10),
              Text(
                ended
                    ? l10n.marathonCompleteTitle
                    : l10n.daysRemainingLabel(daysLeft),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: ended ? AppColors.tulsiGreen : AppColors.saffronBrown,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                target != null && target > 0
                    ? l10n.dailyTargetProgress(totalBooks, target)
                    : '$totalBooks',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (progress != null) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: AppColors.creamBackground,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.saffronBrown,
                    ),
                  ),
                ),
              ],
              if (!ended) ...[
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () => ref
                      .read(marathonRepositoryProvider)
                      .completeMarathon(marathon.id),
                  child: Text(l10n.completeMarathonButton),
                ),
              ],
            ],
          ),
        ),
        if (ended || top3.isNotEmpty) ...[
          const SizedBox(height: 14),
          SevaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: l10n.marathonCompleteTitle),
                const SizedBox(height: 8),
                ...top3.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Text('${e.rank}. '),
                        Expanded(child: Text(e.name)),
                        Text(
                          '${e.books}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppColors.saffronBrown),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: l10n.shareSummaryButton,
                  icon: Icons.share_rounded,
                  onPressed: () {
                    final topLines = top3
                        .map((e) => '${e.rank}. ${e.name} — ${e.books}')
                        .join('\n');
                    final summary =
                        'Hare Krishna 🙏\n${marathon.name}\nTotal Books: $totalBooks\n\n$topLines';
                    SharePlus.instance.share(ShareParams(text: summary));
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

