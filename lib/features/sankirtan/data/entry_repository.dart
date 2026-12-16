import 'package:cloud_firestore/cloud_firestore.dart';

import '../../admin/domain/admin_models.dart';
import '../domain/catalog_book.dart';
import '../domain/daily_stat.dart';
import '../domain/distribution_entry.dart';

typedef EntryWithSyncStatus = ({DistributionEntry entry, bool isPendingSync});

typedef CartEntryItem = ({
  CatalogBook book,
  int qty,
  String? location,
});

/// Repository for `entries/{id}` with transactional `dailyStats` sync.
class EntryRepository {
  EntryRepository({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _entriesRef =>
      _db.collection('entries');

  CollectionReference<Map<String, dynamic>> get _statsRef =>
      _db.collection('dailyStats');

  CollectionReference<Map<String, dynamic>> get _auditRef =>
      _db.collection('auditLogs');

  static const Duration devoteeEditWindow = Duration(minutes: 30);

  /// A devotee can edit or delete a valid entry within 30 minutes of creation.
  static bool canDevoteeModify(
    DistributionEntry entry, {
    DateTime? now,
  }) {
    if (entry.status != EntryStatus.valid || entry.editedByAdmin) {
      return false;
    }
    final created = entry.createdAt;
    if (created == null) return true; // Locally queued before server timestamp
    final diff = (now ?? DateTime.now()).difference(created);
    return diff <= devoteeEditWindow && !diff.isNegative;
  }

  Stream<List<EntryWithSyncStatus>> watchDevoteeEntriesWithPending(
    String centreId,
    String devoteeId, {
    int limit = 100,
  }) {
    if (centreId.isEmpty || devoteeId.isEmpty) {
      return Stream.value(const []);
    }
    return _entriesRef
        .where('centreId', isEqualTo: centreId)
        .where('devoteeId', isEqualTo: devoteeId)
        .orderBy('dateKey', descending: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snap) => snap.docs
              .map(
                (doc) => (
                  entry: DistributionEntry.fromFirestore(doc),
                  isPendingSync: doc.metadata.hasPendingWrites,
                ),
              )
              .toList(),
        );
  }

  Stream<List<DistributionEntry>> watchDevoteeEntries(
    String centreId,
    String devoteeId, {
    int limit = 50,
  }) {
    if (centreId.isEmpty || devoteeId.isEmpty) return Stream.value(const []);
    return _entriesRef
        .where('centreId', isEqualTo: centreId)
        .where('devoteeId', isEqualTo: devoteeId)
        .orderBy('dateKey', descending: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(DistributionEntry.fromFirestore).toList());
  }

  Stream<List<DistributionEntry>> watchCentreEntriesByDate(
    String centreId,
    String dateKey,
  ) {
    if (centreId.isEmpty || dateKey.isEmpty) return Stream.value(const []);
    return _entriesRef
        .where('centreId', isEqualTo: centreId)
        .where('dateKey', isEqualTo: dateKey)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DistributionEntry.fromFirestore).toList());
  }

  Stream<List<DistributionEntry>> watchCentreEntries(
    String centreId, {
    int limit = 500,
  }) {
    if (centreId.isEmpty) return Stream.value(const []);
    return _entriesRef
        .where('centreId', isEqualTo: centreId)
        .orderBy('dateKey', descending: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(DistributionEntry.fromFirestore).toList());
  }

  /// Sums valid logged units (`qty`) for a devotee to compare against sold
  /// quantities during return/hisaab reconciliation.
  Future<int> fetchDevoteeValidUnits(
    String centreId,
    String devoteeId,
  ) async {
    if (centreId.isEmpty || devoteeId.isEmpty) return 0;
    final snap = await _entriesRef
        .where('centreId', isEqualTo: centreId)
        .where('devoteeId', isEqualTo: devoteeId)
        .get();
    var total = 0;
    for (final doc in snap.docs) {
      final entry = DistributionEntry.fromFirestore(doc);
      if (entry.status == EntryStatus.valid) {
        total += entry.qty;
      }
    }
    return total;
  }

  /// Creates an entry and increments `dailyStats/{dateKey_devoteeId}` in the
  /// same write batch (offline-safe).
  Future<String> createEntry({
    required String centreId,
    required String devoteeId,
    required String devoteeName,
    required CatalogBook book,
    required int qty,
    required String dateKey,
    String? location,
  }) async {
    final books = booksFor(book, qty);
    final entryDoc = _entriesRef.doc();
    final statDoc = _statsRef.doc(DailyStat.docId(dateKey, devoteeId));

    final entry = DistributionEntry(
      id: entryDoc.id,
      centreId: centreId,
      devoteeId: devoteeId,
      devoteeName: devoteeName,
      bookId: book.id,
      category: book.category,
      qty: qty,
      books: books,
      location: location?.trim().isEmpty ?? true ? null : location?.trim(),
      dateKey: dateKey,
      editedByAdmin: false,
      status: EntryStatus.valid,
    );

    final delta = DailyStatDelta.forEntry(
      category: book.category,
      bookCode: book.code,
      books: books,
      sign: 1,
    );

    final batch = _db.batch();
    batch.set(entryDoc, entry.toMap(includeServerTimestamp: true));
    batch.set(
      statDoc,
      delta.toFirestoreIncrement(
        centreId: centreId,
        devoteeId: devoteeId,
        devoteeName: devoteeName,
        dateKey: dateKey,
      ),
      SetOptions(merge: true),
    );
    await batch.commit();
    return entryDoc.id;
  }

  /// Saves multiple cart items and updates `dailyStats/{dateKey_devoteeId}`
  /// in a single Firestore batch (works offline).
  Future<void> createEntriesBatch({
    required String centreId,
    required String devoteeId,
    required String devoteeName,
    required String dateKey,
    required List<CartEntryItem> items,
  }) async {
    if (items.isEmpty) return;

    final batch = _db.batch();
    final statDoc = _statsRef.doc(DailyStat.docId(dateKey, devoteeId));

    var totalBooks = 0;
    var sb = 0;
    var kb = 0;
    var bg = 0;
    var maha = 0;
    var big = 0;
    var medium = 0;
    var small = 0;

    for (final item in items) {
      if (item.qty <= 0) continue;
      final books = booksFor(item.book, item.qty);
      final entryDoc = _entriesRef.doc();
      final entry = DistributionEntry(
        id: entryDoc.id,
        centreId: centreId,
        devoteeId: devoteeId,
        devoteeName: devoteeName,
        bookId: item.book.id,
        category: item.book.category,
        qty: item.qty,
        books: books,
        location: item.location?.trim().isEmpty ?? true
            ? null
            : item.location?.trim(),
        dateKey: dateKey,
        editedByAdmin: false,
        status: EntryStatus.valid,
      );
      batch.set(entryDoc, entry.toMap(includeServerTimestamp: true));

      final delta = DailyStatDelta.forEntry(
        category: item.book.category,
        bookCode: item.book.code,
        books: books,
      );
      totalBooks += delta.books;
      sb += delta.sb;
      kb += delta.kb;
      bg += delta.bg;
      maha += delta.maha;
      big += delta.big;
      medium += delta.medium;
      small += delta.small;
    }

    if (totalBooks > 0) {
      final combinedDelta = DailyStatDelta(
        books: totalBooks,
        sb: sb,
        kb: kb,
        bg: bg,
        maha: maha,
        big: big,
        medium: medium,
        small: small,
      );
      batch.set(
        statDoc,
        combinedDelta.toFirestoreIncrement(
          centreId: centreId,
          devoteeId: devoteeId,
          devoteeName: devoteeName,
          dateKey: dateKey,
        ),
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }

  /// Devotee edits their own entry within 30 minutes and adjusts `dailyStats`.
  Future<void> editEntryByDevotee({
    required DistributionEntry existing,
    required int newQty,
    required int booksPerUnit,
    String? bookCode,
    String? newLocation,
  }) async {
    if (newQty <= 0) return;
    final entryRef = _entriesRef.doc(existing.id);
    final statRef =
        _statsRef.doc(DailyStat.docId(existing.dateKey, existing.devoteeId));
    final newBooks = newQty * booksPerUnit;

    await _db.runTransaction((tx) async {
      final snap = await tx.get(entryRef);
      if (!snap.exists) return;
      final current = DistributionEntry.fromFirestore(snap);
      if (current.status != EntryStatus.valid) return;

      final reverse = DailyStatDelta.forEntry(
        category: current.category,
        bookCode: bookCode,
        books: current.books,
        sign: -1,
      );
      final apply = DailyStatDelta.forEntry(
        category: current.category,
        bookCode: bookCode,
        books: newBooks,
        sign: 1,
      );

      final netDelta = DailyStatDelta(
        books: reverse.books + apply.books,
        sb: reverse.sb + apply.sb,
        kb: reverse.kb + apply.kb,
        bg: reverse.bg + apply.bg,
        maha: reverse.maha + apply.maha,
        big: reverse.big + apply.big,
        medium: reverse.medium + apply.medium,
        small: reverse.small + apply.small,
      );

      tx.update(entryRef, {
        'qty': newQty,
        'books': newBooks,
        'location': newLocation?.trim().isEmpty ?? true
            ? null
            : newLocation?.trim(),
      });
      tx.set(
        statRef,
        netDelta.toFirestoreIncrement(
          centreId: current.centreId,
          devoteeId: current.devoteeId,
          devoteeName: current.devoteeName,
          dateKey: current.dateKey,
        ),
        SetOptions(merge: true),
      );
    });
  }

  /// Admin edits an entry's quantity/book, adjusts `dailyStats`, and writes an
  /// `auditLogs` record atomically.
  Future<void> editEntryByAdmin({
    required DistributionEntry existing,
    required CatalogBook newBook,
    required int newQty,
    required String adminUid,
    required String adminName,
    String? existingBookCode,
    String? newLocation,
  }) async {
    final entryRef = _entriesRef.doc(existing.id);
    final statRef =
        _statsRef.doc(DailyStat.docId(existing.dateKey, existing.devoteeId));
    final auditRef = _auditRef.doc();
    final newBooks = booksFor(newBook, newQty);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(entryRef);
      if (!snap.exists) return;
      final current = DistributionEntry.fromFirestore(snap);

      if (current.status == EntryStatus.valid) {
        final reverse = DailyStatDelta.forEntry(
          category: current.category,
          bookCode: existingBookCode,
          books: current.books,
          sign: -1,
        );
        tx.set(
          statRef,
          reverse.toFirestoreIncrement(
            centreId: current.centreId,
            devoteeId: current.devoteeId,
            devoteeName: current.devoteeName,
            dateKey: current.dateKey,
          ),
          SetOptions(merge: true),
        );
      }

      tx.update(entryRef, {
        'bookId': newBook.id,
        'category': newBook.category.name,
        'qty': newQty,
        'books': newBooks,
        'location': newLocation,
        'editedByAdmin': true,
      });

      if (current.status == EntryStatus.valid) {
        final applyNew = DailyStatDelta.forEntry(
          category: newBook.category,
          bookCode: newBook.code,
          books: newBooks,
          sign: 1,
        );
        tx.set(
          statRef,
          applyNew.toFirestoreIncrement(
            centreId: current.centreId,
            devoteeId: current.devoteeId,
            devoteeName: current.devoteeName,
            dateKey: current.dateKey,
          ),
          SetOptions(merge: true),
        );
      }

      tx.set(
        auditRef,
        AuditLog(
          id: auditRef.id,
          centreId: current.centreId,
          whoUid: adminUid,
          whoName: adminName,
          what: 'edit_entry',
          before: {
            'entryId': current.id,
            'bookId': current.bookId,
            'qty': current.qty,
            'books': current.books,
          },
          after: {
            'entryId': current.id,
            'bookId': newBook.id,
            'qty': newQty,
            'books': newBooks,
          },
        ).toMap(),
      );
    });
  }

  /// Admin rejects an entry, reverses its `dailyStats`, and writes `auditLogs`.
  Future<void> rejectEntry({
    required String entryId,
    required String rejectReason,
    required String adminUid,
    required String adminName,
    String? bookCode,
  }) async {
    final entryRef = _entriesRef.doc(entryId);
    final auditRef = _auditRef.doc();
    await _db.runTransaction((tx) async {
      final snap = await tx.get(entryRef);
      if (!snap.exists) return;
      final current = DistributionEntry.fromFirestore(snap);
      if (current.status == EntryStatus.rejected) return;

      final statRef =
          _statsRef.doc(DailyStat.docId(current.dateKey, current.devoteeId));
      final reverse = DailyStatDelta.forEntry(
        category: current.category,
        bookCode: bookCode,
        books: current.books,
        sign: -1,
      );

      tx.update(entryRef, {
        'status': EntryStatus.rejected.firestoreValue,
        'rejectReason': rejectReason.trim(),
        'editedByAdmin': true,
      });
      tx.set(
        statRef,
        reverse.toFirestoreIncrement(
          centreId: current.centreId,
          devoteeId: current.devoteeId,
          devoteeName: current.devoteeName,
          dateKey: current.dateKey,
        ),
        SetOptions(merge: true),
      );
      tx.set(
        auditRef,
        AuditLog(
          id: auditRef.id,
          centreId: current.centreId,
          whoUid: adminUid,
          whoName: adminName,
          what: 'reject_entry',
          before: {
            'entryId': current.id,
            'status': current.status.firestoreValue,
            'books': current.books,
          },
          after: {
            'entryId': current.id,
            'status': EntryStatus.rejected.firestoreValue,
            'rejectReason': rejectReason.trim(),
          },
        ).toMap(),
      );
    });
  }

  /// Admin deletes an entry and reverses `dailyStats` if it was valid.
  Future<void> deleteEntry({
    required String entryId,
    String? bookCode,
  }) async {
    final entryRef = _entriesRef.doc(entryId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(entryRef);
      if (!snap.exists) return;
      final current = DistributionEntry.fromFirestore(snap);

      if (current.status == EntryStatus.valid) {
        final statRef =
            _statsRef.doc(DailyStat.docId(current.dateKey, current.devoteeId));
        final reverse = DailyStatDelta.forEntry(
          category: current.category,
          bookCode: bookCode,
          books: current.books,
          sign: -1,
        );
        tx.set(
          statRef,
          reverse.toFirestoreIncrement(
            centreId: current.centreId,
            devoteeId: current.devoteeId,
            devoteeName: current.devoteeName,
            dateKey: current.dateKey,
          ),
          SetOptions(merge: true),
        );
      }

      tx.delete(entryRef);
    });
  }
}

