import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/book_counting.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/data/stock_repository.dart';
import '../sankirtan/domain/catalog_book.dart';
import '../sankirtan/domain/stock_item.dart';
import '../sankirtan/domain/stock_movement.dart';
import '../sankirtan/providers/sankirtan_providers.dart';

enum _LangFilter { all, hi, en }

class StockTab extends ConsumerStatefulWidget {
  const StockTab({super.key});

  @override
  ConsumerState<StockTab> createState() => _StockTabState();
}

class _StockTabState extends ConsumerState<StockTab> {
  BookCategory? _selectedCategory;
  _LangFilter _langFilter = _LangFilter.all;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CatalogBook> _filterBooks(List<CatalogBook> books) {
    final q = _searchQuery.trim().toLowerCase();
    return books.where((book) {
      if (_selectedCategory != null && book.category != _selectedCategory) {
        return false;
      }
      if (_langFilter == _LangFilter.hi &&
          book.language != CatalogLanguage.hi &&
          book.language != CatalogLanguage.none) {
        return false;
      }
      if (_langFilter == _LangFilter.en &&
          book.language != CatalogLanguage.en &&
          book.language != CatalogLanguage.none) {
        return false;
      }
      if (q.isNotEmpty) {
        final en = (book.titleEn ?? '').toLowerCase();
        final hi = (book.titleHi ?? '').toLowerCase();
        final code = (book.code ?? '').toLowerCase();
        if (!en.contains(q) && !hi.contains(q) && !code.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  String _languageTag(AppLocalizations l10n, CatalogLanguage lang) {
    return switch (lang) {
      CatalogLanguage.en => l10n.languageEnShort,
      CatalogLanguage.hi => l10n.languageHiShort,
      CatalogLanguage.none => l10n.languageAll,
    };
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

  Future<void> _openReceiveSheet({
    required List<CatalogBook> books,
    CatalogBook? preselected,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.read(currentUserProvider).asData?.value;
    if (user == null || books.isEmpty) return;

    var selectedBook = preselected ?? books.first;
    var qty = 1;
    final noteController = TextEditingController();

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
                  SectionHeader(title: l10n.receiveStockTitle),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedBook.id,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.selectBookLabel),
                    items: books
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
                        selectedBook = books.firstWhere((b) => b.id == id);
                      });
                    },
                  ),
                  const SizedBox(height: 16),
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
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: l10n.noteOptionalLabel,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: l10n.confirmButton,
                    onPressed: () async {
                      final confirmed = await _confirmDialog(
                        l10n.confirmActionTitle,
                        '${selectedBook.displayNameForLocale(localeCode)}: +$qty',
                      );
                      if (!confirmed) return;

                      try {
                        final movementId = await ref
                            .read(stockRepositoryProvider)
                            .receiveStock(
                              centreId: user.centreId,
                              bookId: selectedBook.id,
                              qty: qty,
                              byUid: user.uid,
                              note: noteController.text,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;

                        final receivedAt = DateTime.now();
                        final undoneBookId = selectedBook.id;
                        final undoneQty = qty;
                        showSuccessFeedback(
                          context,
                          l10n.stockReceivedMessage,
                          duration: const Duration(seconds: 10),
                          undoLabel: l10n.undoButton,
                          onUndo: () async {
                            if (DateTime.now().difference(receivedAt).inSeconds >
                                10) {
                              return;
                            }
                            try {
                              await ref
                                  .read(stockRepositoryProvider)
                                  .undoReceiveStock(
                                    centreId: user.centreId,
                                    bookId: undoneBookId,
                                    movementId: movementId,
                                    qty: undoneQty,
                                  );
                              if (mounted) {
                                showSuccessFeedback(
                                  context,
                                  l10n.stockUndoneMessage,
                                );
                              }
                            } catch (_) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.errorInsufficientStock),
                                  ),
                                );
                              }
                            }
                          },
                        );
                      } on StockFailure catch (e) {
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        final msg = e.code == StockFailureCode.offlineRequired
                            ? l10n.errorInternetRequired
                            : e.code == StockFailureCode.permissionDenied
                                ? l10n.errorPermissionDenied
                                : l10n.errorGeneric;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                        );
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
    noteController.dispose();
  }

  Future<void> _openAdjustSheet(CatalogBook book) async {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.read(currentUserProvider).asData?.value;
    if (user == null) return;

    var delta = 0;
    final reasonController = TextEditingController();
    String? errorText;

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
                    title: l10n.adjustStockTitle,
                    subtitle: book.displayNameForLocale(localeCode),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.quantityLabel,
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                      QuantityStepper(
                        value: delta,
                        allowNegative: true,
                        onChanged: (v) => setSheetState(() => delta = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: reasonController,
                    decoration: InputDecoration(
                      labelText: l10n.reasonRequiredLabel,
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: l10n.confirmButton,
                    onPressed: () async {
                      if (delta == 0) {
                        setSheetState(
                          () => errorText = l10n.errorQuantityPositive,
                        );
                        return;
                      }
                      if (reasonController.text.trim().isEmpty) {
                        setSheetState(
                          () => errorText = l10n.errorReasonRequired,
                        );
                        return;
                      }

                      final sign = delta > 0 ? '+$delta' : '$delta';
                      final confirmed = await _confirmDialog(
                        l10n.confirmActionTitle,
                        '${book.displayNameForLocale(localeCode)}: $sign',
                      );
                      if (!confirmed) return;

                      try {
                        await ref.read(stockRepositoryProvider).adjustStock(
                              centreId: user.centreId,
                              bookId: book.id,
                              delta: delta,
                              byUid: user.uid,
                              reason: reasonController.text,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        showSuccessFeedback(context, l10n.stockAdjustedMessage);
                      } on StockFailure catch (e) {
                        setSheetState(() {
                          errorText = switch (e.code) {
                            StockFailureCode.insufficientStock =>
                              l10n.errorInsufficientStock,
                            StockFailureCode.offlineRequired =>
                              l10n.errorInternetRequired,
                            StockFailureCode.permissionDenied =>
                              l10n.errorPermissionDenied,
                            _ => l10n.errorGeneric,
                          };
                        });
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
    reasonController.dispose();
  }

  void _openMovementHistory(CatalogBook book, List<CatalogBook> allBooks) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.parchmentCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => _BookMovementHistorySheet(
        book: book,
        onReceive: () {
          Navigator.of(ctx).pop();
          _openReceiveSheet(books: allBooks, preselected: book);
        },
        onAdjust: () {
          Navigator.of(ctx).pop();
          _openAdjustSheet(book);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final catalogAsync = ref.watch(centreCatalogProvider);
    final stockAsync = ref.watch(centreStockProvider);

    final allBooks = catalogAsync.asData?.value ?? const <CatalogBook>[];
    final stockList = stockAsync.asData?.value ?? const <StockItem>[];
    final stockMap = {for (final s in stockList) s.bookId: s};
    final filtered = _filterBooks(allBooks);

    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            decoration: InputDecoration(
                              hintText: l10n.searchBooksHint,
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: AppDesign.buttonHeight,
                          child: ElevatedButton.icon(
                            onPressed: allBooks.isEmpty
                                ? null
                                : () => _openReceiveSheet(books: allBooks),
                            icon: const Icon(Icons.add_box_outlined, size: 20),
                            label: Text(l10n.stockAayaButton),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text(l10n.allCategories),
                            selected: _selectedCategory == null,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = null),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.categoryMahaBig),
                            selected: _selectedCategory == BookCategory.mahaBig,
                            onSelected: (_) => setState(
                              () => _selectedCategory = BookCategory.mahaBig,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.categoryBig),
                            selected: _selectedCategory == BookCategory.big,
                            onSelected: (_) => setState(
                              () => _selectedCategory = BookCategory.big,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.categoryMedium),
                            selected: _selectedCategory == BookCategory.medium,
                            onSelected: (_) => setState(
                              () => _selectedCategory = BookCategory.medium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.categorySmall),
                            selected: _selectedCategory == BookCategory.small,
                            onSelected: (_) => setState(
                              () => _selectedCategory = BookCategory.small,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text(l10n.languageAll),
                            selected: _langFilter == _LangFilter.all,
                            onSelected: (_) =>
                                setState(() => _langFilter = _LangFilter.all),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.languageHiShort),
                            selected: _langFilter == _LangFilter.hi,
                            onSelected: (_) =>
                                setState(() => _langFilter = _LangFilter.hi),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.languageEnShort),
                            selected: _langFilter == _LangFilter.en,
                            onSelected: (_) =>
                                setState(() => _langFilter = _LangFilter.en),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: catalogAsync.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppColors.gold),
                      )
                    : filtered.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(20),
                            child: EmptyState(message: l10n.noBooksFoundMessage),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final book = filtered[index];
                              final stock = stockMap[book.id] ??
                                  StockItem(
                                    bookId: book.id,
                                    centreId: book.centreId,
                                    total: 0,
                                    issued: 0,
                                    available: 0,
                                  );
                              return SevaCard(
                                onTap: () =>
                                    _openMovementHistory(book, allBooks),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            book.displayNameForLocale(
                                              localeCode,
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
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
                                            _languageTag(l10n, book.language),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium,
                                          ),
                                        ),
                                        if (stock.isLowStock) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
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
                                              l10n.lowBadge,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                    color: AppColors.roseAccent,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        _StockStatChip(
                                          label: l10n.totalLabel,
                                          value: '${stock.total}',
                                        ),
                                        const SizedBox(width: 12),
                                        _StockStatChip(
                                          label: l10n.issuedLabel,
                                          value: '${stock.issued}',
                                        ),
                                        const SizedBox(width: 12),
                                        _StockStatChip(
                                          label: l10n.availableLabel,
                                          value: '${stock.available}',
                                          highlightColor: stock.isLowStock
                                              ? AppColors.roseAccent
                                              : AppColors.tulsiGreen,
                                        ),
                                      ],
                                    ),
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

class _StockStatChip extends StatelessWidget {
  const _StockStatChip({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.creamBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                  ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: highlightColor ?? AppColors.woodBrownText,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookMovementHistorySheet extends ConsumerWidget {
  const _BookMovementHistorySheet({
    required this.book,
    required this.onReceive,
    required this.onAdjust,
  });

  final CatalogBook book;
  final VoidCallback onReceive;
  final VoidCallback onAdjust;

  String _typeLabel(AppLocalizations l10n, StockMovementType type) {
    return switch (type) {
      StockMovementType.receive => l10n.movementTypeReceive,
      StockMovementType.issue => l10n.movementTypeIssue,
      StockMovementType.returnBook => l10n.movementTypeReturn,
      StockMovementType.adjust => l10n.movementTypeAdjust,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final movementsAsync = ref.watch(bookMovementsProvider(book.id));
    final users = ref.watch(centreUsersProvider).asData?.value ?? const [];
    final userNames = {for (final u in users) u.uid: u.name};

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.68,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: l10n.movementHistoryTitle,
                subtitle: book.displayNameForLocale(localeCode),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: l10n.stockAayaButton,
                      onPressed: onReceive,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAdjust,
                      child: Text(l10n.adjustStockButton),
                    ),
                  ),
                ],
              ),
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              Expanded(
                child: movementsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.gold),
                  ),
                  error: (_, _) => EmptyState(message: l10n.errorGeneric),
                  data: (movements) {
                    if (movements.isEmpty) {
                      return EmptyState(message: l10n.noMovementsMessage);
                    }
                    return ListView.separated(
                      controller: scrollController,
                      itemCount: movements.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final m = movements[index];
                        final byName = userNames[m.byUid] ?? m.byUid;
                        final devoteeName = m.devoteeId != null
                            ? userNames[m.devoteeId]
                            : null;
                        final whenText = m.createdAt != null
                            ? DateFormat('dd MMM, HH:mm')
                                .format(IstDateHelper.toIst(m.createdAt!))
                            : '';
                        return SevaCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _typeLabel(l10n, m.type),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    Text(
                                      devoteeName != null
                                          ? '$byName -> $devoteeName'
                                          : byName,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    if (m.note.isNotEmpty)
                                      Text(
                                        m.note,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${m.qty >= 0 ? '+' : ''}${m.qty}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: m.type == StockMovementType.issue
                                              ? AppColors.roseAccent
                                              : AppColors.tulsiGreen,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  if (whenText.isNotEmpty)
                                    Text(
                                      whenText,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(fontSize: 12),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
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
