import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/book_counting.dart';
import '../../../core/constants/user_role.dart';
import '../../auth/domain/app_user.dart';
import '../domain/daily_stat.dart';
import '../domain/distribution_entry.dart';
import '../domain/stock_item.dart';
import 'catalog_repository.dart';

/// Admin-only generator for clearly labelled DEMO data using neutral names.
/// Never hardcodes any real person's name.
class DemoDataSeeder {
  DemoDataSeeder({
    FirebaseFirestore? firestore,
    CatalogRepository? catalogRepository,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _catalogRepo = catalogRepository ?? CatalogRepository(firestore: firestore);

  final FirebaseFirestore _db;
  final CatalogRepository _catalogRepo;

  Future<void> seedDemoData({required String centreId}) async {
    await _catalogRepo.seedCatalog(centreId);

    final now = IstDateHelper.nowIst();
    final todayKey = IstDateHelper.dateKey(now);
    final yesterdayKey =
        IstDateHelper.dateKey(now.subtract(const Duration(days: 1)));

    const demoUsers = [
      (
        id: 'demo_devotee_1',
        name: 'DEMO Devotee 1',
        role: UserRole.devotee,
        phone: '+919000000001',
      ),
      (
        id: 'demo_devotee_2',
        name: 'DEMO Devotee 2',
        role: UserRole.devotee,
        phone: '+919000000002',
      ),
      (
        id: 'demo_leader_1',
        name: 'DEMO Team Leader 1',
        role: UserRole.teamLeader,
        phone: '+919000000003',
      ),
    ];

    final batch = _db.batch();

    for (final u in demoUsers) {
      final docId = '${centreId}_${u.id}';
      final user = AppUser(
        uid: docId,
        name: u.name,
        phone: u.phone,
        role: u.role,
        centreId: centreId,
        active: true,
      );
      batch.set(
        _db.collection('users').doc(docId),
        user.toFirestore(includeCreatedAt: true),
        SetOptions(merge: true),
      );
    }

    // Seed sample stock for Maha Big & Big titles
    final sampleStock = [
      (bookId: '${centreId}_sb_canto1', total: 25, issued: 4),
      (bookId: '${centreId}_sb_set', total: 6, issued: 1),
      (bookId: '${centreId}_bg', total: 120, issued: 30),
      (bookId: '${centreId}_kb', total: 40, issued: 8),
    ];
    for (final s in sampleStock) {
      batch.set(
        _db.collection('stock').doc(s.bookId),
        StockItem(
          bookId: s.bookId,
          centreId: centreId,
          total: s.total,
          issued: s.issued,
          available: s.total - s.issued,
        ).toMap(),
        SetOptions(merge: true),
      );
    }

    // Seed deterministic DEMO entries & dailyStats for today and yesterday
    final demoEntries = [
      (
        id: '${centreId}_demo_e1',
        user: demoUsers[0],
        bookId: '${centreId}_bg',
        bookCode: 'bg',
        category: BookCategory.big,
        qty: 8,
        books: 8,
        dateKey: todayKey,
      ),
      (
        id: '${centreId}_demo_e2',
        user: demoUsers[1],
        bookId: '${centreId}_sb_set',
        bookCode: 'sb_set',
        category: BookCategory.mahaBig,
        qty: 1,
        books: 18,
        dateKey: todayKey,
      ),
      (
        id: '${centreId}_demo_e3',
        user: demoUsers[2],
        bookId: '${centreId}_kb',
        bookCode: 'kb',
        category: BookCategory.big,
        qty: 5,
        books: 5,
        dateKey: yesterdayKey,
      ),
    ];

    for (final e in demoEntries) {
      final devoteeUid = '${centreId}_${e.user.id}';
      final entry = DistributionEntry(
        id: e.id,
        centreId: centreId,
        devoteeId: devoteeUid,
        devoteeName: e.user.name,
        bookId: e.bookId,
        category: e.category,
        qty: e.qty,
        books: e.books,
        location: 'DEMO Location',
        dateKey: e.dateKey,
      );
      batch.set(
        _db.collection('entries').doc(e.id),
        entry.toMap(includeServerTimestamp: true),
        SetOptions(merge: true),
      );

      final delta = DailyStatDelta.forEntry(
        category: e.category,
        bookCode: e.bookCode,
        books: e.books,
      );
      batch.set(
        _db.collection('dailyStats').doc(DailyStat.docId(e.dateKey, devoteeUid)),
        DailyStat(
          id: DailyStat.docId(e.dateKey, devoteeUid),
          centreId: centreId,
          devoteeId: devoteeUid,
          devoteeName: e.user.name,
          dateKey: e.dateKey,
          books: delta.books,
          sb: delta.sb,
          kb: delta.kb,
          bg: delta.bg,
          maha: delta.maha,
          big: delta.big,
          medium: delta.medium,
          small: delta.small,
        ).toMap(),
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }
}
