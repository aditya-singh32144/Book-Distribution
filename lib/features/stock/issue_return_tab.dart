import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/domain/app_user.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/data/stock_repository.dart';
import '../sankirtan/domain/book_issue.dart';
import '../sankirtan/domain/catalog_book.dart';
import '../sankirtan/domain/stock_item.dart';
import '../sankirtan/providers/sankirtan_providers.dart';

enum _IssueReturnMode { issue, returnBooks }

class IssueReturnTab extends ConsumerStatefulWidget {
  const IssueReturnTab({
    super.key,
    this.readOnlyTeamLeader = false,
  });

  final bool readOnlyTeamLeader;

  @override
  ConsumerState<IssueReturnTab> createState() => _IssueReturnTabState();
}

class _IssueReturnTabState extends ConsumerState<IssueReturnTab> {
  _IssueReturnMode _mode = _IssueReturnMode.issue;
  AppUser? _selectedDevotee;
  final Map<String, int> _issueQuantities = {};
  final Map<String, ({int returned, int sold})> _returnLines = {};
  int? _loggedUnitsForDevotee;
  bool _isSubmitting = false;

  Future<void> _pickDevotee(List<AppUser> users) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<AppUser>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.parchmentCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => _DevoteeSearchSheet(
        users: users,
        searchHint: l10n.searchDevoteeHint,
        title: l10n.selectDevoteeLabel,
      ),
    );
    if (picked == null) return;
    setState(() {
      _selectedDevotee = picked;
      _issueQuantities.clear();
      _returnLines.clear();
      _loggedUnitsForDevotee = null;
    });

    final currentUser = ref.read(currentUserProvider).asData?.value;
    if (currentUser != null) {
      final units = await ref
          .read(entryRepositoryProvider)
          .fetchDevoteeValidUnits(currentUser.centreId, picked.uid);
      if (mounted) {
        setState(() => _loggedUnitsForDevotee = units);
      }
    }
  }

  Future<bool> _confirmDialog(String title, String body) async {
    final l10n = AppLocalizations.of(context)!;
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentCard,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.confirmButton),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  Future<void> _submitIssue(List<CatalogBook> catalog) async {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.read(currentUserProvider).asData?.value;
    final devotee = _selectedDevotee;
    if (admin == null || devotee == null) return;

    final items = _issueQuantities.entries
        .where((e) => e.value > 0)
        .map((e) => (bookId: e.key, qty: e.value))
        .toList();
    if (items.isEmpty) return;

    final localeCode = Localizations.localeOf(context).languageCode;
    final bookMap = {for (final b in catalog) b.id: b};
    final summary = items
        .map((i) =>
            '${bookMap[i.bookId]?.displayNameForLocale(localeCode) ?? i.bookId}: ${i.qty}')
        .join('\n');

    final confirmed = await _confirmDialog(
      l10n.confirmActionTitle,
      '${devotee.name}\n\n$summary',
    );
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(stockRepositoryProvider).issueBooks(
            centreId: admin.centreId,
            devoteeId: devotee.uid,
            byUid: admin.uid,
            items: items,
          );
      if (!mounted) return;
      setState(() => _issueQuantities.clear());
      showSuccessFeedback(context, l10n.issueSuccessMessage);
    } on StockFailure catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        StockFailureCode.insufficientStock => l10n.errorInsufficientStock,
        StockFailureCode.offlineRequired => l10n.errorInternetRequired,
        StockFailureCode.permissionDenied => l10n.errorPermissionDenied,
        _ => l10n.errorGeneric,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitReturn(List<BookIssue> devoteeIssues) async {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.read(currentUserProvider).asData?.value;
    final devotee = _selectedDevotee;
    if (admin == null || devotee == null) return;

    final lines = <({
      String issueId,
      String bookId,
      int qtyReturned,
      int qtySold,
    })>[];

    for (final issue in devoteeIssues) {
      final line = _returnLines[issue.id] ?? (returned: 0, sold: 0);
      if ((line.returned + line.sold) != issue.qtyPending) {
        return;
      }
      lines.add((
        issueId: issue.id,
        bookId: issue.bookId,
        qtyReturned: line.returned,
        qtySold: line.sold,
      ));
    }

    if (lines.isEmpty) return;

    final totalReturned = lines.fold<int>(0, (s, l) => s + l.qtyReturned);
    final totalSold = lines.fold<int>(0, (s, l) => s + l.qtySold);

    final confirmed = await _confirmDialog(
      l10n.confirmActionTitle,
      '${devotee.name}\n${l10n.returnedLabel}: $totalReturned, ${l10n.soldLabel}: $totalSold',
    );
    if (!confirmed) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(stockRepositoryProvider).returnIssues(
            centreId: admin.centreId,
            devoteeId: devotee.uid,
            byUid: admin.uid,
            lines: lines,
          );
      if (!mounted) return;
      setState(() => _returnLines.clear());
      showSuccessFeedback(context, l10n.returnSuccessMessage);
    } on StockFailure catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        StockFailureCode.offlineRequired => l10n.errorInternetRequired,
        StockFailureCode.permissionDenied => l10n.errorPermissionDenied,
        _ => l10n.errorGeneric,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentUser = ref.watch(currentUserProvider).asData?.value;
    final users = ref.watch(centreUsersProvider).asData?.value ?? const [];
    final catalog = ref.watch(centreCatalogProvider).asData?.value ?? const [];
    final stockList = ref.watch(centreStockProvider).asData?.value ?? const [];
    final openIssues = ref.watch(openIssuesProvider).asData?.value ?? const [];

    if (widget.readOnlyTeamLeader) {
      return _TeamLeaderIssuesView(
        teamId: currentUser?.teamId,
        users: users,
        catalog: catalog,
        openIssues: openIssues,
      );
    }

    final Map<String, StockItem> stockMap = {
      for (final s in stockList) s.bookId: s,
    };
    final catalogMap = {for (final b in catalog) b.id: b};
    final localeCode = Localizations.localeOf(context).languageCode;

    final devoteeOpenIssues = _selectedDevotee == null
        ? const <BookIssue>[]
        : openIssues
            .where((i) => i.devoteeId == _selectedDevotee!.uid)
            .toList();

    final allReturnLinesMatched = devoteeOpenIssues.isNotEmpty &&
        devoteeOpenIssues.every((issue) {
          final line = _returnLines[issue.id] ?? (returned: 0, sold: 0);
          return (line.returned + line.sold) == issue.qtyPending;
        });

    final totalSoldEntered = devoteeOpenIssues.fold<int>(0, (sum, issue) {
      final line = _returnLines[issue.id] ?? (returned: 0, sold: 0);
      return sum + line.sold;
    });

    final hasHisaabMismatch = _mode == _IssueReturnMode.returnBooks &&
        _selectedDevotee != null &&
        _loggedUnitsForDevotee != null &&
        devoteeOpenIssues.isNotEmpty &&
        totalSoldEntered != _loggedUnitsForDevotee!;

    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 10,
                children: [
                  ChoiceChip(
                    label: Text(l10n.issueBooksLabel),
                    selected: _mode == _IssueReturnMode.issue,
                    onSelected: (_) =>
                        setState(() => _mode = _IssueReturnMode.issue),
                  ),
                  ChoiceChip(
                    label: Text(l10n.returnBooksLabel),
                    selected: _mode == _IssueReturnMode.returnBooks,
                    onSelected: (_) =>
                        setState(() => _mode = _IssueReturnMode.returnBooks),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SevaCard(
                onTap: users.isEmpty ? null : () => _pickDevotee(users),
                child: Row(
                  children: [
                    GoldRingAvatar(
                      initials: _selectedDevotee?.initials ?? '?',
                      size: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.selectDevoteeLabel,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            _selectedDevotee?.name ?? l10n.searchDevoteeHint,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.search_rounded),
                  ],
                ),
              ),
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              if (_selectedDevotee == null)
                EmptyState(message: l10n.selectDevoteeLabel)
              else if (_mode == _IssueReturnMode.issue) ...[
                SectionHeader(title: l10n.addBooksLabel),
                const SizedBox(height: 12),
                ...catalog.where((b) => (stockMap[b.id]?.available ?? 0) > 0).map(
                  (book) {
                    final available = stockMap[book.id]?.available ?? 0;
                    final currentQty = _issueQuantities[book.id] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SevaCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    book.displayNameForLocale(localeCode),
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${l10n.availableLabel}: $available',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            QuantityStepper(
                              value: currentQty,
                              min: 0,
                              max: available,
                              onChanged: (v) {
                                setState(() {
                                  if (v <= 0) {
                                    _issueQuantities.remove(book.id);
                                  } else {
                                    _issueQuantities[book.id] = v;
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: l10n.reviewAndConfirmButton,
                  isLoading: _isSubmitting,
                  onPressed: _issueQuantities.values.any((v) => v > 0)
                      ? () => _submitIssue(catalog)
                      : null,
                ),
              ] else ...[
                if (devoteeOpenIssues.isEmpty)
                  EmptyState(message: l10n.noOpenIssuesMessage)
                else ...[
                  if (hasHisaabMismatch) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.blush.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.roseAccent),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.roseAccent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.hisaabMismatchWarning(
                                totalSoldEntered,
                                _loggedUnitsForDevotee!,
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.woodBrownText),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  ...devoteeOpenIssues.map((issue) {
                    final book = catalogMap[issue.bookId];
                    final line =
                        _returnLines[issue.id] ?? (returned: 0, sold: 0);
                    final diff =
                        issue.qtyPending - (line.returned + line.sold);
                    final matched = diff == 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SevaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    book?.displayNameForLocale(localeCode) ??
                                        issue.bookId,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                if (matched)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.tulsiGreen,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        l10n.matchedLabel,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: AppColors.tulsiGreen,
                                            ),
                                      ),
                                    ],
                                  )
                                else
                                  Text(
                                    l10n.remainingDiffLabel(diff),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: AppColors.roseAccent),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.issuedLabel}: ${issue.qtyPending}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.returnedLabel),
                                QuantityStepper(
                                  value: line.returned,
                                  min: 0,
                                  max: issue.qtyPending,
                                  onChanged: (v) {
                                    setState(() {
                                      _returnLines[issue.id] = (
                                        returned: v,
                                        sold: line.sold,
                                      );
                                    });
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.soldLabel),
                                QuantityStepper(
                                  value: line.sold,
                                  min: 0,
                                  max: issue.qtyPending,
                                  onChanged: (v) {
                                    setState(() {
                                      _returnLines[issue.id] = (
                                        returned: line.returned,
                                        sold: v,
                                      );
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: l10n.reviewAndConfirmButton,
                    isLoading: _isSubmitting,
                    onPressed: allReturnLinesMatched
                        ? () => _submitReturn(devoteeOpenIssues)
                        : null,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamLeaderIssuesView extends StatelessWidget {
  const _TeamLeaderIssuesView({
    required this.teamId,
    required this.users,
    required this.catalog,
    required this.openIssues,
  });

  final String? teamId;
  final List<AppUser> users;
  final List<CatalogBook> catalog;
  final List<BookIssue> openIssues;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final teamMemberIds = teamId == null
        ? <String>{}
        : users
            .where((u) => u.teamId == teamId)
            .map((u) => u.uid)
            .toSet();
    final teamIssues =
        openIssues.where((i) => teamMemberIds.contains(i.devoteeId)).toList();

    final userMap = {for (final u in users) u.uid: u.name};
    final bookMap = {for (final b in catalog) b.id: b};

    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: teamIssues.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: EmptyState(message: l10n.noTeamIssuesMessage),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: teamIssues.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final issue = teamIssues[index];
                    return SevaCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userMap[issue.devoteeId] ?? issue.devoteeId,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  bookMap[issue.bookId]
                                          ?.displayNameForLocale(localeCode) ??
                                      issue.bookId,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${l10n.issuedLabel}: ${issue.qtyPending}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: AppColors.saffronBrown),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _DevoteeSearchSheet extends StatefulWidget {
  const _DevoteeSearchSheet({
    required this.users,
    required this.searchHint,
    required this.title,
  });

  final List<AppUser> users;
  final String searchHint;
  final String title;

  @override
  State<_DevoteeSearchSheet> createState() => _DevoteeSearchSheetState();
}

class _DevoteeSearchSheetState extends State<_DevoteeSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.users.where((u) {
      if (q.isEmpty) return true;
      return u.name.toLowerCase().contains(q) ||
          u.phone.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: widget.title),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final u = filtered[index];
                    return ListTile(
                      onTap: () => Navigator.of(context).pop(u),
                      leading: GoldRingAvatar(
                        initials: u.initials,
                        size: 42,
                        showGoldRing: false,
                      ),
                      title: Text(u.name),
                      subtitle: Text(u.phone),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
