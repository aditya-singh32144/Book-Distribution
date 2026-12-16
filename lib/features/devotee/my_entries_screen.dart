import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../sankirtan/data/entry_repository.dart';
import '../sankirtan/domain/catalog_book.dart';
import '../sankirtan/domain/distribution_entry.dart';
import '../sankirtan/providers/sankirtan_providers.dart';

enum _EntriesFilter { today, thisWeek }

class MyEntriesScreen extends ConsumerStatefulWidget {
  const MyEntriesScreen({super.key});

  @override
  ConsumerState<MyEntriesScreen> createState() => _MyEntriesScreenState();
}

class _MyEntriesScreenState extends ConsumerState<MyEntriesScreen> {
  _EntriesFilter _filter = _EntriesFilter.today;

  Future<void> _editEntry(
    DistributionEntry entry,
    CatalogBook? book,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    var qty = entry.qty;
    final locationController = TextEditingController(text: entry.location ?? '');
    final booksPerUnit = book?.booksPerUnit ??
        (entry.qty > 0 ? (entry.books ~/ entry.qty) : 1);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.parchmentCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(title: l10n.editEntryTitle),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.quantityLabel,
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                      QuantityStepper(
                        value: qty,
                        min: 1,
                        onChanged: (v) => setSheetState(() => qty = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: locationController,
                    decoration: InputDecoration(
                      labelText: l10n.locationOptionalLabel,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: l10n.saveProfileButton,
                    onPressed: () async {
                      await ref.read(entryRepositoryProvider).editEntryByDevotee(
                            existing: entry,
                            newQty: qty,
                            booksPerUnit: booksPerUnit,
                            bookCode: book?.code,
                            newLocation: locationController.text,
                          );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    locationController.dispose();
  }

  Future<void> _deleteEntry(
    DistributionEntry entry,
    CatalogBook? book,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentCard,
        title: Text(l10n.deleteEntryTitle),
        content: Text(l10n.deleteEntryMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(entryRepositoryProvider).deleteEntry(
          entryId: entry.id,
          bookCode: book?.code,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final entriesAsync = ref.watch(devoteeEntriesWithPendingProvider);
    final catalog = ref.watch(centreCatalogProvider).asData?.value ?? const [];
    final bookMap = {for (final b in catalog) b.id: b};

    final nowIst = IstDateHelper.nowIst();
    final todayKey = IstDateHelper.dateKey(nowIst);
    final weekStartIst = nowIst.subtract(Duration(days: nowIst.weekday - 1));
    final weekStartKey = IstDateHelper.dateKey(weekStartIst);

    final allItems = entriesAsync.asData?.value ?? const <EntryWithSyncStatus>[];
    final filtered = allItems.where((item) {
      final key = item.entry.dateKey;
      if (_filter == _EntriesFilter.today) return key == todayKey;
      return key.compareTo(weekStartKey) >= 0 && key.compareTo(todayKey) <= 0;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myEntriesTitle)),
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.todayLabel),
                      selected: _filter == _EntriesFilter.today,
                      onSelected: (_) =>
                          setState(() => _filter = _EntriesFilter.today),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: Text(l10n.thisWeekLabel),
                      selected: _filter == _EntriesFilter.thisWeek,
                      onSelected: (_) =>
                          setState(() => _filter = _EntriesFilter.thisWeek),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entriesAsync.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.gold),
                      )
                    : filtered.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(20),
                            child: EmptyState(message: l10n.noEntriesMessage),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              final entry = item.entry;
                              final book = bookMap[entry.bookId];
                              final canModify =
                                  EntryRepository.canDevoteeModify(entry);
                              final isRejected =
                                  entry.status == EntryStatus.rejected;
                              final timeText = entry.createdAt != null
                                  ? DateFormat('dd MMM, HH:mm').format(
                                      IstDateHelper.toIst(entry.createdAt!),
                                    )
                                  : '';

                              return SevaCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            book?.displayNameForLocale(
                                                  localeCode,
                                                ) ??
                                                entry.bookId,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                        ),
                                        Text(
                                          '${entry.books}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                color: isRejected
                                                    ? AppColors.error
                                                    : AppColors.saffronBrown,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        if (timeText.isNotEmpty)
                                          Text(
                                            timeText,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        if (entry.location != null &&
                                            entry.location!.isNotEmpty)
                                          Text(
                                            '• ${entry.location}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        if (item.isPendingSync)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.warmHighlight,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: AppColors.gold,
                                              ),
                                            ),
                                            child: Text(
                                              l10n.syncPendingLabel,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                    color:
                                                        AppColors.saffronBrown,
                                                  ),
                                            ),
                                          ),
                                        if (entry.editedByAdmin)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.creamBackground,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: AppColors.brassBorder,
                                              ),
                                            ),
                                            child: Text(
                                              l10n.editedByAdminBadge,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                    color:
                                                        AppColors.saffronBrown,
                                                  ),
                                            ),
                                          ),
                                        if (isRejected)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.blush,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: AppColors.roseAccent,
                                              ),
                                            ),
                                            child: Text(
                                              l10n.rejectedBadge,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                    color: AppColors.roseAccent,
                                                  ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (isRejected &&
                                        (entry.rejectReason?.isNotEmpty ??
                                            false)) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n.rejectedReasonPrefix(
                                          entry.rejectReason!,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: AppColors.error),
                                      ),
                                    ],
                                    if (canModify) ...[
                                      const SizedBox(height: 8),
                                      Wrap(
                                        alignment: WrapAlignment.end,
                                        spacing: 8,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () =>
                                                _editEntry(entry, book),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 18,
                                            ),
                                            label: Text(l10n.editButton),
                                          ),
                                          TextButton.icon(
                                            onPressed: () =>
                                                _deleteEntry(entry, book),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color: AppColors.error,
                                            ),
                                            label: Text(
                                              l10n.deleteButton,
                                              style: const TextStyle(
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

