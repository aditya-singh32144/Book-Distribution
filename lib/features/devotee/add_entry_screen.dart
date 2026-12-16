import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/book_counting.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/data/entry_repository.dart';
import '../sankirtan/domain/catalog_book.dart';
import '../sankirtan/providers/sankirtan_providers.dart';

enum _EntryLangFilter { all, hi, en }

class AddEntryScreen extends ConsumerStatefulWidget {
  const AddEntryScreen({super.key});

  @override
  ConsumerState<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends ConsumerState<AddEntryScreen> {
  int _step = 0; // 0: category, 1: book, 2: qty & location
  BookCategory? _selectedCategory;
  _EntryLangFilter _langFilter = _EntryLangFilter.all;
  String _searchQuery = '';
  CatalogBook? _selectedBook;
  int _qty = 1;
  final _locationController = TextEditingController();
  final List<CartEntryItem> _cart = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  List<CatalogBook> _filteredBooks(
    List<CatalogBook> allBooks,
    List<String> recentIds,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = allBooks.where((b) {
      if (_selectedCategory != null && b.category != _selectedCategory) {
        return false;
      }
      if (_langFilter == _EntryLangFilter.hi &&
          b.language != CatalogLanguage.hi &&
          b.language != CatalogLanguage.none) {
        return false;
      }
      if (_langFilter == _EntryLangFilter.en &&
          b.language != CatalogLanguage.en &&
          b.language != CatalogLanguage.none) {
        return false;
      }
      if (q.isNotEmpty) {
        final en = (b.titleEn ?? '').toLowerCase();
        final hi = (b.titleHi ?? '').toLowerCase();
        if (!en.contains(q) && !hi.contains(q)) return false;
      }
      return true;
    }).toList();

    // Recently used titles first, preserving catalog sortOrder otherwise.
    filtered.sort((a, b) {
      final idxA = recentIds.indexOf(a.id);
      final idxB = recentIds.indexOf(b.id);
      if (idxA != -1 && idxB != -1) return idxA.compareTo(idxB);
      if (idxA != -1) return -1;
      if (idxB != -1) return 1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return filtered;
  }

  void _addCurrentToCart() {
    final book = _selectedBook;
    if (book == null || _qty <= 0) return;

    setState(() {
      _cart.add((
        book: book,
        qty: _qty,
        location: _locationController.text.trim(),
      ));
      _selectedBook = null;
      _qty = 1;
      _step = 0;
    });
  }

  Future<void> _saveCart() async {
    final user = ref.read(currentUserProvider).asData?.value;
    if (user == null) return;

    final itemsToSave = List<CartEntryItem>.from(_cart);
    if (_selectedBook != null && _qty > 0 && _step == 2) {
      itemsToSave.add((
        book: _selectedBook!,
        qty: _qty,
        location: _locationController.text.trim(),
      ));
    }
    if (itemsToSave.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final dateKey = IstDateHelper.dateKey(DateTime.now());
      await ref.read(entryRepositoryProvider).createEntriesBatch(
            centreId: user.centreId,
            devoteeId: user.uid,
            devoteeName: user.name,
            dateKey: dateKey,
            items: itemsToSave,
          );

      final prefs = ref.read(recentEntryPrefsProvider);
      await prefs.recordRecentBookIds(
        itemsToSave.map((e) => e.book.id).toList(),
      );
      for (final item in itemsToSave) {
        await prefs.recordRecentLocation(item.location);
      }

      if (!mounted) return;
      await _showThankYouPulse();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _showThankYouPulse() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const _ThankYouPulseDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final catalogAsync = ref.watch(centreCatalogProvider);
    final allBooks = catalogAsync.asData?.value ?? const <CatalogBook>[];
    final recentBookIds = ref.watch(recentEntryPrefsProvider).getRecentBookIds();
    final recentLocations =
        ref.watch(recentEntryPrefsProvider).getRecentLocations();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addEntryFab),
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _step -= 1),
              )
            : null,
      ),
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_step == 0) ...[
                      SectionHeader(title: l10n.chooseCategoryTitle),
                      const SizedBox(height: 14),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.25,
                        children: [
                          _CategoryCard(
                            label: l10n.categoryMahaBig,
                            icon: Icons.auto_stories_outlined,
                            onTap: () => setState(() {
                              _selectedCategory = BookCategory.mahaBig;
                              _step = 1;
                            }),
                          ),
                          _CategoryCard(
                            label: l10n.categoryBig,
                            icon: Icons.menu_book_outlined,
                            onTap: () => setState(() {
                              _selectedCategory = BookCategory.big;
                              _step = 1;
                            }),
                          ),
                          _CategoryCard(
                            label: l10n.categoryMedium,
                            icon: Icons.book_outlined,
                            onTap: () => setState(() {
                              _selectedCategory = BookCategory.medium;
                              _step = 1;
                            }),
                          ),
                          _CategoryCard(
                            label: l10n.categorySmall,
                            icon: Icons.import_contacts_outlined,
                            onTap: () => setState(() {
                              _selectedCategory = BookCategory.small;
                              _step = 1;
                            }),
                          ),
                        ],
                      ),
                    ] else if (_step == 1) ...[
                      SectionHeader(title: l10n.chooseBookTitle),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: l10n.searchBooksHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.languageAll),
                            selected: _langFilter == _EntryLangFilter.all,
                            onSelected: (_) =>
                                setState(() => _langFilter = _EntryLangFilter.all),
                          ),
                          ChoiceChip(
                            label: Text(l10n.languageHiShort),
                            selected: _langFilter == _EntryLangFilter.hi,
                            onSelected: (_) =>
                                setState(() => _langFilter = _EntryLangFilter.hi),
                          ),
                          ChoiceChip(
                            label: Text(l10n.languageEnShort),
                            selected: _langFilter == _EntryLangFilter.en,
                            onSelected: (_) =>
                                setState(() => _langFilter = _EntryLangFilter.en),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (catalogAsync.isLoading)
                        const Center(
                          child: CircularProgressIndicator(color: AppColors.gold),
                        )
                      else ...[
                        ..._filteredBooks(allBooks, recentBookIds).map((book) {
                          final subtitle = book.booksPerUnit == 1
                              ? l10n.countsAsOneBook
                              : l10n.countsAsBooks(book.booksPerUnit);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SevaCard(
                              padding: const EdgeInsets.all(14),
                              onTap: () => setState(() {
                                _selectedBook = book;
                                _qty = 1;
                                _step = 2;
                              }),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          book.displayNameForLocale(localeCode),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        if (_selectedCategory ==
                                            BookCategory.mahaBig)
                                          Text(
                                            subtitle,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppColors.saffronBrown,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          );
                        }),
                        if (_filteredBooks(allBooks, recentBookIds).isEmpty)
                          EmptyState(message: l10n.noBooksFoundMessage),
                      ],
                    ] else if (_step == 2 && _selectedBook != null) ...[
                      SectionHeader(
                        title: l10n.enterQtyLocationTitle,
                        subtitle:
                            _selectedBook!.displayNameForLocale(localeCode),
                      ),
                      const SizedBox(height: 14),
                      SevaCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.quantityLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      l10n.countsAsBooks(
                                        booksFor(_selectedBook!, _qty),
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.tulsiGreen,
                                          ),
                                    ),
                                  ],
                                ),
                                QuantityStepper(
                                  value: _qty,
                                  min: 1,
                                  onChanged: (v) => setState(() => _qty = v),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _locationController,
                              decoration: InputDecoration(
                                labelText: l10n.locationOptionalLabel,
                                hintText: l10n.locationHint,
                                prefixIcon:
                                    const Icon(Icons.place_outlined),
                              ),
                            ),
                            if (recentLocations.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: recentLocations
                                    .map(
                                      (loc) => ActionChip(
                                        label: Text(loc),
                                        onPressed: () {
                                          _locationController.text = loc;
                                        },
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                            const SizedBox(height: 18),
                            OutlinedButton.icon(
                              onPressed: _addCurrentToCart,
                              icon: const Icon(Icons.add_shopping_cart_rounded),
                              label: Text(l10n.addToListButton),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (_cart.isNotEmpty) ...[
                      const HandDrawnDivider(ornament: DividerOrnament.lotus),
                      SectionHeader(title: l10n.cartItemsTitle),
                      const SizedBox(height: 10),
                      ..._cart.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        final total = booksFor(item.book, item.qty);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SevaCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.book
                                            .displayNameForLocale(localeCode),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      Text(
                                        '${item.qty} × ${item.book.booksPerUnit} = $total',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      setState(() => _cart.removeAt(idx)),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              if (_cart.isNotEmpty || (_step == 2 && _selectedBook != null))
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: PrimaryButton(
                    label: l10n.saveAllButton(
                      _cart.length +
                          (_step == 2 && _selectedBook != null ? 1 : 0),
                    ),
                    isLoading: _isSaving,
                    onPressed: _saveCart,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SevaCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34, color: AppColors.saffronBrown),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _ThankYouPulseDialog extends StatefulWidget {
  const _ThankYouPulseDialog();

  @override
  State<_ThankYouPulseDialog> createState() => _ThankYouPulseDialogState();
}

class _ThankYouPulseDialogState extends State<_ThankYouPulseDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDesign.gentleMotion,
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.94, end: 1.04).animate(
      CurvedAnimation(parent: _controller, curve: AppDesign.gentleCurve),
    );

    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: AppColors.parchmentCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.cardRadius),
        side: const BorderSide(
          color: AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scale,
              child: const GoldRingFrame(
                size: 84,
                ringWidth: 2.5,
                child: Center(
                  child: LotusOrnament(
                    size: 40,
                    color: AppColors.saffronBrown,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.thankYouTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.thankYouSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

