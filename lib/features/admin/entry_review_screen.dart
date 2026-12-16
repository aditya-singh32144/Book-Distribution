import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/user_role.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/domain/catalog_book.dart';
import '../sankirtan/domain/distribution_entry.dart';
import '../sankirtan/providers/sankirtan_providers.dart';

class EntryReviewScreen extends ConsumerStatefulWidget {
  const EntryReviewScreen({super.key});

  @override
  ConsumerState<EntryReviewScreen> createState() => _EntryReviewScreenState();
}

class _EntryReviewScreenState extends ConsumerState<EntryReviewScreen> {
  late DateTime _selectedDate;
  String? _selectedDevoteeId;

  @override
  void initState() {
    super.initState();
    final nowIst = IstDateHelper.nowIst();
    _selectedDate = DateTime.utc(nowIst.year, nowIst.month, nowIst.day);
  }

  Future<void> _pickDate() async {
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

  Future<void> _editEntry(
    DistributionEntry entry,
    List<CatalogBook> catalog,
    CatalogBook? currentBook,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.read(currentUserProvider).asData?.value;
    if (admin == null || catalog.isEmpty) return;

    var selectedBook = currentBook ?? catalog.first;
    var qty = entry.qty;
    final locCtrl = TextEditingController(text: entry.location ?? '');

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
            final localeCode = Localizations.localeOf(ctx).languageCode;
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
                  SectionHeader(
                    title: l10n.editEntryTitle,
                    subtitle: entry.devoteeName,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedBook.id,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.selectBookLabel),
                    items: catalog
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(
                              b.displayNameForLocale(localeCode),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
                      if (id == null) return;
                      setSheetState(() {
                        selectedBook = catalog.firstWhere((b) => b.id == id);
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.quantityLabel),
                      QuantityStepper(
                        value: qty,
                        min: 1,
                        onChanged: (v) => setSheetState(() => qty = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: locCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.locationOptionalLabel,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: l10n.confirmButton,
                    onPressed: () async {
                      await ref.read(entryRepositoryProvider).editEntryByAdmin(
                            existing: entry,
                            newBook: selectedBook,
                            newQty: qty,
                            adminUid: admin.uid,
                            adminName: admin.name,
                            existingBookCode: currentBook?.code,
                            newLocation: locCtrl.text,
                          );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (mounted) {
                        showSuccessFeedback(context, l10n.profileSavedMessage);
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    locCtrl.dispose();
  }

  Future<void> _rejectEntry(
    DistributionEntry entry,
    CatalogBook? currentBook,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.read(currentUserProvider).asData?.value;
    if (admin == null) return;

    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentCard,
        title: Text(l10n.rejectButton),
        content: TextField(
          controller: reasonCtrl,
          decoration: InputDecoration(labelText: l10n.rejectReasonLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonCtrl.text.trim().isEmpty) return;
              Navigator.of(ctx).pop(true);
            },
            child: Text(l10n.rejectButton),
          ),
        ],
      ),
    );
    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();

    if (confirmed != true || reason.isEmpty) return;
    await ref.read(entryRepositoryProvider).rejectEntry(
          entryId: entry.id,
          rejectReason: reason,
          adminUid: admin.uid,
          adminName: admin.name,
          bookCode: currentBook?.code,
        );
    if (mounted) {
      showSuccessFeedback(context, l10n.rejectedBadge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final currentUser = ref.watch(currentUserProvider).asData?.value;
    final isAdmin = currentUser?.role == UserRole.admin;
    final users = ref.watch(centreUsersProvider).asData?.value ?? const [];
    final catalog = ref.watch(centreCatalogProvider).asData?.value ?? const [];
    final entries = ref.watch(centreEntriesProvider).asData?.value ?? const [];

    final catalogMap = {for (final b in catalog) b.id: b};
    final dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final teamMemberIds = (currentUser?.role == UserRole.teamLeader &&
            currentUser?.teamId != null)
        ? users
            .where((u) => u.teamId == currentUser!.teamId)
            .map((u) => u.uid)
            .toSet()
        : null;

    final filtered = entries.where((e) {
      if (e.dateKey != dateKey) return false;
      if (teamMemberIds != null && !teamMemberIds.contains(e.devoteeId)) {
        return false;
      }
      if (_selectedDevoteeId != null && e.devoteeId != _selectedDevoteeId) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.entryReviewTitle)),
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  children: [
                    SevaCard(
                      padding: const EdgeInsets.all(12),
                      onTap: _pickDate,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.saffronBrown,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              DateFormat('dd MMM yyyy').format(_selectedDate),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const Icon(Icons.edit_calendar_outlined),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedDevoteeId,
                      decoration: InputDecoration(labelText: l10n.selectDevoteeLabel),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.allCategories),
                        ),
                        ...users
                            .where((u) =>
                                teamMemberIds == null ||
                                teamMemberIds.contains(u.uid))
                            .map(
                              (u) => DropdownMenuItem<String?>(
                                value: u.uid,
                                child: Text(u.name),
                              ),
                            ),
                      ],
                      onChanged: (v) => setState(() => _selectedDevoteeId = v),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: EmptyState(message: l10n.noEntriesMessage),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
                          final book = catalogMap[entry.bookId];
                          final isRejected =
                              entry.status == EntryStatus.rejected;

                          return SevaCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.devoteeName,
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
                                Text(
                                  book?.displayNameForLocale(localeCode) ??
                                      entry.bookId,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                if (entry.editedByAdmin)
                                  Text(
                                    l10n.editedByAdminBadge,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.saffronBrown,
                                        ),
                                  ),
                                if (isRejected &&
                                    (entry.rejectReason?.isNotEmpty ?? false))
                                  Text(
                                    l10n.rejectedReasonPrefix(
                                      entry.rejectReason!,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: AppColors.error),
                                  ),
                                if (isAdmin && !isRejected) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () =>
                                            _editEntry(entry, catalog, book),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                        label: Text(l10n.editButton),
                                      ),
                                      TextButton.icon(
                                        onPressed: () =>
                                            _rejectEntry(entry, book),
                                        icon: const Icon(
                                          Icons.block_rounded,
                                          size: 18,
                                          color: AppColors.error,
                                        ),
                                        label: Text(
                                          l10n.rejectButton,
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

