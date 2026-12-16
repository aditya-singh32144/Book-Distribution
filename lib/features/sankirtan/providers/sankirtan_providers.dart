import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/domain/centre.dart';
import '../../auth/providers/auth_providers.dart';
import '../../devotee/data/recent_entry_prefs.dart';
import '../data/catalog_repository.dart';
import '../data/daily_stat_repository.dart';
import '../data/demo_data_seeder.dart';
import '../data/entry_repository.dart';
import '../data/issue_repository.dart';
import '../data/marathon_repository.dart';
import '../data/stock_movement_repository.dart';
import '../data/stock_repository.dart';
import '../domain/book_issue.dart';
import '../domain/catalog_book.dart';
import '../domain/daily_stat.dart';
import '../domain/distribution_entry.dart';
import '../domain/marathon.dart';
import '../domain/stock_item.dart';
import '../domain/stock_movement.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository();
});

final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return StockRepository();
});

final stockMovementRepositoryProvider =
    Provider<StockMovementRepository>((ref) {
  return StockMovementRepository();
});

final issueRepositoryProvider = Provider<IssueRepository>((ref) {
  return IssueRepository();
});

final entryRepositoryProvider = Provider<EntryRepository>((ref) {
  return EntryRepository();
});

final dailyStatRepositoryProvider = Provider<DailyStatRepository>((ref) {
  return DailyStatRepository();
});

final demoDataSeederProvider = Provider<DemoDataSeeder>((ref) {
  return DemoDataSeeder(
    catalogRepository: ref.watch(catalogRepositoryProvider),
  );
});

final centreCatalogProvider = StreamProvider<List<CatalogBook>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(catalogRepositoryProvider).watchActiveCatalog(centreId);
});

final centreStockProvider = StreamProvider<List<StockItem>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(stockRepositoryProvider).watchCentreStock(centreId);
});

final centreUsersProvider = StreamProvider<List<AppUser>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(userRepositoryProvider).watchCentreUsers(centreId);
});

final openIssuesProvider = StreamProvider<List<BookIssue>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(issueRepositoryProvider).watchOpenIssues(centreId);
});

final bookMovementsProvider =
    StreamProvider.family<List<StockMovement>, String>((ref, bookId) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref
      .watch(stockMovementRepositoryProvider)
      .watchBookMovements(centreId, bookId);
});

final currentCentreProvider = StreamProvider<Centre?>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  if (centreId.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('centres')
      .doc(centreId)
      .snapshots()
      .map((snap) => snap.exists ? Centre.fromFirestore(snap) : null);
});

final devoteeIssuesProvider = StreamProvider<List<BookIssue>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(issueRepositoryProvider)
      .watchDevoteeIssues(user.centreId, user.uid);
});

final devoteeEntriesWithPendingProvider =
    StreamProvider<List<EntryWithSyncStatus>>((ref) {
  final user = ref.watch(currentUserProvider).asData?.value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(entryRepositoryProvider)
      .watchDevoteeEntriesWithPending(user.centreId, user.uid);
});

final todayLeaderboardProvider = StreamProvider<List<DailyStat>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  final todayKey = IstDateHelper.dateKey(DateTime.now());
  return ref
      .watch(dailyStatRepositoryProvider)
      .watchLeaderboardForDate(centreId, todayKey);
});

final recentEntryPrefsProvider = Provider<RecentEntryPrefs>((ref) {
  return RecentEntryPrefs(ref.watch(sharedPreferencesProvider));
});

final marathonRepositoryProvider = Provider<MarathonRepository>((ref) {
  return MarathonRepository();
});

final activeMarathonProvider = StreamProvider<Marathon?>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(marathonRepositoryProvider).watchActiveMarathon(centreId);
});

final rangeStatsProvider = StreamProvider.family<List<DailyStat>,
    ({String startKey, String endKey})>((ref, range) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref
      .watch(dailyStatRepositoryProvider)
      .watchStatsInRange(centreId, range.startKey, range.endKey);
});

final centreEntriesProvider = StreamProvider<List<DistributionEntry>>((ref) {
  final centreId =
      ref.watch(currentUserProvider).asData?.value?.centreId ?? '';
  return ref.watch(entryRepositoryProvider).watchCentreEntries(centreId);
});
