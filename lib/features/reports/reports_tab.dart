import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/domain/catalog_book.dart';
import '../sankirtan/domain/distribution_entry.dart';
import '../sankirtan/providers/sankirtan_providers.dart';
import 'domain/report_builder.dart';

class ReportsTab extends ConsumerStatefulWidget {
  const ReportsTab({super.key});

  @override
  ConsumerState<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends ConsumerState<ReportsTab> {
  late DateTime _selectedDate;
  late DateTime _csvStart;
  late DateTime _csvEnd;

  @override
  void initState() {
    super.initState();
    final nowIst = IstDateHelper.nowIst();
    final yesterday = nowIst.subtract(const Duration(days: 1));
    _selectedDate = DateTime.utc(yesterday.year, yesterday.month, yesterday.day);
    _csvEnd = DateTime.utc(nowIst.year, nowIst.month, nowIst.day);
    _csvStart = DateTime.utc(nowIst.year, nowIst.month, 1);
  }

  Future<void> _pickReportDate() async {
    final nowIst = IstDateHelper.nowIst();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(nowIst.year, nowIst.month, nowIst.day),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = DateTime.utc(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _pickCsvRange() async {
    final nowIst = IstDateHelper.nowIst();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: _csvStart, end: _csvEnd),
      firstDate: DateTime(2020),
      lastDate: DateTime(nowIst.year, nowIst.month, nowIst.day),
    );
    if (picked == null) return;
    setState(() {
      _csvStart = DateTime.utc(
        picked.start.year,
        picked.start.month,
        picked.start.day,
      );
      _csvEnd = DateTime.utc(
        picked.end.year,
        picked.end.month,
        picked.end.day,
      );
    });
  }

  Future<void> _shareCsv(
    List<DistributionEntry> entries,
    Map<String, CatalogBook> catalogById,
  ) async {
    final csv = ReportBuilder.buildCsvExport(
      entries: entries,
      catalogById: catalogById,
      startKey: DateFormat('yyyy-MM-dd').format(_csvStart),
      endKey: DateFormat('yyyy-MM-dd').format(_csvEnd),
    );
    await SharePlus.instance.share(
      ShareParams(
        text: csv,
        subject: 'sankirtan_${DateFormat('yyyy-MM-dd').format(_csvStart)}.csv',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final adminUser = ref.watch(currentUserProvider).asData?.value;
    final entries =
        ref.watch(centreEntriesProvider).asData?.value ?? const [];
    final catalog =
        ref.watch(centreCatalogProvider).asData?.value ?? const [];
    final catalogById = {for (final b in catalog) b.id: b};

    final monthly = ReportBuilder.buildMonthlySummary(
      entries: entries,
      monthDate: _selectedDate,
    );

    final formattedDate = DateFormat('dd MMM yyyy').format(_selectedDate);
    final csvStartStr = DateFormat('dd MMM').format(_csvStart);
    final csvEndStr = DateFormat('dd MMM yyyy').format(_csvEnd);

    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SevaCard(
                onTap: _pickReportDate,
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.saffronBrown,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.reportDateLabel,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            formattedDate,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.edit_calendar_outlined),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: l10n.dailyCategoryReportButton,
                icon: Icons.summarize_outlined,
                onPressed: () {
                  final text = ReportBuilder.buildDailyCategoryReport(
                    entries: entries,
                    date: _selectedDate,
                  );
                  context.push(
                    AppRoutes.reportPreview,
                    extra: (
                      title: l10n.dailyCategoryReportButton,
                      text: text,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  final adminName = adminUser?.name ?? '';
                  final text = ReportBuilder.buildDevoteeWiseReport(
                    entries: entries,
                    catalogById: catalogById,
                    date: _selectedDate,
                    adminName: adminName,
                  );
                  context.push(
                    AppRoutes.reportPreview,
                    extra: (
                      title: l10n.devoteeWiseReportButton,
                      text: text,
                    ),
                  );
                },
                icon: const Icon(Icons.people_outline_rounded),
                label: Text(l10n.devoteeWiseReportButton),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.leaderboard),
                icon: const Icon(Icons.emoji_events_outlined),
                label: Text(l10n.openLeaderboardButton),
              ),
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              SectionHeader(
                title: l10n.monthlySummaryTitle,
                subtitle: DateFormat('MMMM yyyy').format(_selectedDate),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: BigNumberTile(
                      count: '${monthly.maha}',
                      label: l10n.categoryMahaBig,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BigNumberTile(
                      count: '${monthly.big}',
                      label: l10n.categoryBig,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: BigNumberTile(
                      count: '${monthly.medium}',
                      label: l10n.categoryMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BigNumberTile(
                      count: '${monthly.small}',
                      label: l10n.categorySmall,
                    ),
                  ),
                ],
              ),
              if (monthly.byDevotee.isNotEmpty) ...[
                const SizedBox(height: 12),
                SevaCard(
                  child: Column(
                    children: monthly.byDevotee
                        .map(
                          (d) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(child: Text(d.name)),
                                Text(
                                  '${d.books}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: AppColors.saffronBrown),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              const HandDrawnDivider(ornament: DividerOrnament.tulsi),
              SectionHeader(title: l10n.csvExportTitle),
              const SizedBox(height: 10),
              SevaCard(
                onTap: _pickCsvRange,
                child: Row(
                  children: [
                    const Icon(
                      Icons.date_range_outlined,
                      color: AppColors.saffronBrown,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.dateRangeLabel(csvStartStr, csvEndStr),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _shareCsv(entries, catalogById),
                icon: const Icon(Icons.file_download_outlined),
                label: Text(l10n.shareCsvButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

