import 'package:book_distribution/core/constants/app_constants.dart';
import 'package:book_distribution/core/constants/book_counting.dart';
import 'package:book_distribution/core/constants/user_role.dart';
import 'package:book_distribution/core/utils/ist_time.dart';
import 'package:book_distribution/features/auth/data/auth_repository.dart';
import 'package:book_distribution/features/auth/domain/app_user.dart';
import 'package:book_distribution/features/auth/domain/centre.dart';
import 'package:book_distribution/features/auth/domain/role_guard.dart';
import 'package:book_distribution/features/announcements/domain/announcement.dart';
import 'package:book_distribution/features/devotee/data/recent_entry_prefs.dart';
import 'package:book_distribution/features/devotee/domain/milestone_badges.dart';
import 'package:book_distribution/features/leaderboard/domain/leaderboard_entry.dart';
import 'package:book_distribution/features/sankirtan/data/catalog_seed.dart';
import 'package:book_distribution/features/sankirtan/data/entry_repository.dart';
import 'package:book_distribution/features/sankirtan/data/stock_repository.dart';
import 'package:book_distribution/features/sankirtan/domain/marathon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:book_distribution/features/sankirtan/domain/book_issue.dart';
import 'package:book_distribution/features/sankirtan/domain/catalog_book.dart';
import 'package:book_distribution/features/sankirtan/domain/daily_stat.dart';
import 'package:book_distribution/features/sankirtan/domain/distribution_entry.dart';
import 'package:book_distribution/features/sankirtan/domain/stock_item.dart';
import 'package:book_distribution/features/sankirtan/domain/stock_movement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Book counting rules', () {
    test('Maha Big 1st Canto only counts as 1 per quantity', () {
      expect(
        calculateWeightedBookCount(
          category: BookCategory.mahaBig,
          quantity: 3,
          mahaBigVariant: MahaBigVariant.firstCantoOnly,
        ),
        3,
      );
    });

    test('Maha Big Full Set counts as 18 per set', () {
      expect(
        calculateWeightedBookCount(
          category: BookCategory.mahaBig,
          quantity: 2,
          mahaBigVariant: MahaBigVariant.fullSet,
        ),
        36,
      );
    });

    test('Big, Medium, and Small count as 1 per book', () {
      expect(
        calculateWeightedBookCount(category: BookCategory.big, quantity: 4),
        4,
      );
      expect(
        calculateWeightedBookCount(category: BookCategory.medium, quantity: 5),
        5,
      );
      expect(
        calculateWeightedBookCount(category: BookCategory.small, quantity: 7),
        7,
      );
    });

    test('Zero or negative quantities return 0', () {
      expect(
        calculateWeightedBookCount(
          category: BookCategory.mahaBig,
          quantity: 0,
          mahaBigVariant: MahaBigVariant.fullSet,
        ),
        0,
      );
      expect(
        calculateWeightedBookCount(category: BookCategory.small, quantity: -2),
        0,
      );
    });
  });

  group('UserRole parsing', () {
    test('Parses known roles and falls back to devotee safely', () {
      expect(UserRole.fromString('devotee'), UserRole.devotee);
      expect(UserRole.fromString('teamLeader'), UserRole.teamLeader);
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString(null), UserRole.devotee);
      expect(UserRole.fromString('unknown'), UserRole.devotee);
    });
  });

  group('Asia/Kolkata (IST) time helpers', () {
    test('Converts UTC crossing midnight into next IST day', () {
      // 2026-12-15 19:00 UTC == 2026-12-16 00:30 IST
      final utcLate = DateTime.utc(2026, 12, 15, 19, 0);
      final ist = IstTime.toIst(utcLate);
      expect(ist.year, 2026);
      expect(ist.month, 12);
      expect(ist.day, 16);
      expect(ist.hour, 0);
      expect(ist.minute, 30);
      expect(IstTime.dateKey(utcLate), '2026-12-16');
    });

    test('isTodayIst and isYesterdayIst respect IST boundaries', () {
      final ref = DateTime.utc(2026, 12, 15, 19, 0); // 2026-12-16 00:30 IST
      final sameIstDay = DateTime.utc(2026, 12, 16, 10, 0); // 2026-12-16 15:30 IST
      final prevIstDay = DateTime.utc(2026, 12, 15, 10, 0); // 2026-12-15 15:30 IST

      expect(IstTime.isTodayIst(sameIstDay, referenceNow: ref), isTrue);
      expect(IstTime.isYesterdayIst(prevIstDay, referenceNow: ref), isTrue);
      expect(IstTime.isTodayIst(prevIstDay, referenceNow: ref), isFalse);
      expect(IstDateHelper.dateKey(ref), '2026-12-16');
      expect(IstDateHelper.isToday(sameIstDay, referenceNow: ref), isTrue);
      expect(IstDateHelper.isYesterday(prevIstDay, referenceNow: ref), isTrue);
      expect(AppConstants.appName, 'Book Distribution');
    });
  });

  group('Auth & RoleGuard rules', () {
    test('Phone normalization defaults 10-digit Indian number to +91', () {
      expect(normalizePhoneNumber('9876543210'), '+919876543210');
      expect(normalizePhoneNumber('+91 98765 43210'), '+919876543210');
      expect(isValidIndianOrE164Phone('+919876543210'), isTrue);
    });

    test('Centre.generateCode produces 6-character uppercase code', () {
      final code = Centre.generateCode();
      expect(code.length, 6);
      expect(RegExp(r'^[A-Z2-9]{6}$').hasMatch(code), isTrue);
    });

    test('RoleGuard ensures at least one active admin remains', () {
      const soleAdmin = AppUser(
        uid: 'u1',
        name: 'Member One',
        phone: '+919876543210',
        role: UserRole.admin,
        centreId: 'c1',
        active: true,
      );
      const devotee = AppUser(
        uid: 'u2',
        name: 'Member Two',
        phone: '+919876543211',
        role: UserRole.devotee,
        centreId: 'c1',
        active: true,
      );

      // Cannot demote or deactivate sole active admin
      expect(
        RoleGuard.canModifyMember(
          centreUsers: const [soleAdmin, devotee],
          targetUid: 'u1',
          newRole: UserRole.teamLeader,
        ),
        isFalse,
      );
      expect(
        RoleGuard.canModifyMember(
          centreUsers: const [soleAdmin, devotee],
          targetUid: 'u1',
          newActive: false,
        ),
        isFalse,
      );

      // Can demote an admin when another active admin exists
      final secondAdmin = devotee.copyWith(role: UserRole.admin);
      expect(
        RoleGuard.canModifyMember(
          centreUsers: [soleAdmin, secondAdmin],
          targetUid: 'u1',
          newRole: UserRole.devotee,
        ),
        isTrue,
      );
    });
  });

  group('Catalog seed, booksFor, and sankirtan models', () {
    test('CatalogSeed builds exact 86 titles with expected counts and weights', () {
      final books = CatalogSeed.buildForCentre('c1');
      expect(books.length, 86);
      expect(books.map((b) => b.id).toSet().length, 86);

      final maha = books.where((b) => b.category == BookCategory.mahaBig).toList();
      final big = books.where((b) => b.category == BookCategory.big).toList();
      final medEn = books
          .where((b) =>
              b.category == BookCategory.medium &&
              b.language == CatalogLanguage.en)
          .toList();
      final medHi = books
          .where((b) =>
              b.category == BookCategory.medium &&
              b.language == CatalogLanguage.hi)
          .toList();
      final smlEn = books
          .where((b) =>
              b.category == BookCategory.small &&
              b.language == CatalogLanguage.en)
          .toList();
      final smlHi = books
          .where((b) =>
              b.category == BookCategory.small &&
              b.language == CatalogLanguage.hi)
          .toList();

      expect(maha.length, 2);
      expect(big.length, 2);
      expect(medEn.length, 19);
      expect(medHi.length, 19);
      expect(smlEn.length, 24);
      expect(smlHi.length, 20);

      final sbSet = maha.firstWhere((b) => b.code == 'sb_set');
      final sbCanto1 = maha.firstWhere((b) => b.code == 'sb_canto1');
      expect(booksFor(sbSet, 2), 36);
      expect(booksFor(sbCanto1, 3), 3);
      expect(booksFor(sbSet, 0), 0);

      expect(medEn.first.displayName, 'Basics of Bhagavad-gita');
      expect(medHi.first.displayName, 'भगवद्गीता की मूलभूत शिक्षाएँ');
      expect(smlEn.first.displayName, 'Beyond Birth and Death');
      expect(smlHi.first.displayName, 'जन्म मृत्यु से परे');
    });

    test('DailyStatDelta computes forward and reverse deltas accurately', () {
      final addSet = DailyStatDelta.forEntry(
        category: BookCategory.mahaBig,
        bookCode: 'sb_set',
        books: 18,
        sign: 1,
      );
      expect(addSet.books, 18);
      expect(addSet.sb, 18);
      expect(addSet.maha, 18);
      expect(addSet.bg, 0);

      final reverseBg = DailyStatDelta.forEntry(
        category: BookCategory.big,
        bookCode: 'bg',
        books: 4,
        sign: -1,
      );
      expect(reverseBg.books, -4);
      expect(reverseBg.bg, -4);
      expect(reverseBg.big, -4);
      expect(reverseBg.sb, 0);
    });

    test('Typed models round-trip fromMap / toMap cleanly', () {
      const stock = StockItem(
        bookId: 'b1',
        centreId: 'c1',
        total: 50,
        issued: 12,
        available: 38,
      );
      final stockParsed = StockItem.fromMap('b1', stock.toMap());
      expect(stockParsed.available, 38);
      expect(stockParsed.isLowStock, isFalse);

      const movement = StockMovement(
        id: 'm1',
        centreId: 'c1',
        bookId: 'b1',
        type: StockMovementType.issue,
        qty: 5,
        devoteeId: 'u1',
        byUid: 'admin1',
        note: 'Issued',
      );
      final movParsed = StockMovement.fromMap('m1', movement.toMap());
      expect(movParsed.type, StockMovementType.issue);
      expect(movParsed.qty, 5);

      const issue = BookIssue(
        id: 'i1',
        centreId: 'c1',
        devoteeId: 'u1',
        bookId: 'b1',
        qtyIssued: 10,
        qtyReturned: 2,
        qtySold: 5,
        status: IssueStatus.open,
      );
      final issueParsed = BookIssue.fromMap('i1', issue.toMap());
      expect(issueParsed.qtyPending, 3);

      const entry = DistributionEntry(
        id: 'e1',
        centreId: 'c1',
        devoteeId: 'u1',
        devoteeName: 'DEMO Devotee 1',
        bookId: 'b1',
        category: BookCategory.big,
        qty: 3,
        books: 3,
        dateKey: '2026-12-15',
      );
      final entryParsed = DistributionEntry.fromMap('e1', entry.toMap());
      expect(entryParsed.books, 3);
      expect(entryParsed.status, EntryStatus.valid);

      const stat = DailyStat(
        id: '2026-12-15_u1',
        centreId: 'c1',
        devoteeId: 'u1',
        devoteeName: 'DEMO Devotee 1',
        dateKey: '2026-12-15',
        books: 18,
        sb: 18,
        maha: 18,
      );
      final statParsed = DailyStat.fromMap(stat.id, stat.toMap());
      expect(statParsed.sb, 18);
      expect(statParsed.books, 18);
    });

    test('EntryRepository.canDevoteeModify enforces 30-minute edit window', () {
      final now = DateTime.utc(2026, 12, 15, 12, 0);
      final recentEntry = DistributionEntry(
        id: 'e1',
        centreId: 'c1',
        devoteeId: 'u1',
        devoteeName: 'DEMO Devotee 1',
        bookId: 'b1',
        category: BookCategory.big,
        qty: 1,
        books: 1,
        dateKey: '2026-12-15',
        createdAt: now.subtract(const Duration(minutes: 15)),
      );
      final oldEntry = DistributionEntry(
        id: 'e2',
        centreId: 'c1',
        devoteeId: 'u1',
        devoteeName: 'DEMO Devotee 1',
        bookId: 'b1',
        category: BookCategory.big,
        qty: 1,
        books: 1,
        dateKey: '2026-12-15',
        createdAt: now.subtract(const Duration(minutes: 31)),
      );
      final rejectedEntry = recentEntry.copyWith(status: EntryStatus.rejected);

      expect(EntryRepository.canDevoteeModify(recentEntry, now: now), isTrue);
      expect(EntryRepository.canDevoteeModify(oldEntry, now: now), isFalse);
      expect(EntryRepository.canDevoteeModify(rejectedEntry, now: now), isFalse);
    });

    test('RecentEntryPrefs stores MRU books and recent locations', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final recent = RecentEntryPrefs(prefs);

      await recent.recordRecentBookIds(['b1', 'b2']);
      await recent.recordRecentBookIds(['b3', 'b1']);
      expect(recent.getRecentBookIds(), ['b3', 'b1', 'b2']);

      await recent.recordRecentLocation('Gate');
      await recent.recordRecentLocation('Market');
      await recent.recordRecentLocation('Gate');
      expect(recent.getRecentLocations(), ['Gate', 'Market']);
    });

    test('LeaderboardAggregator ranks ties equally, sorts alphabetically, includes 0-book devotees', () {
      const users = [
        AppUser(
          uid: 'u1',
          name: 'Zara Devotee',
          phone: '+911',
          role: UserRole.devotee,
          centreId: 'c1',
          teamId: 'Team A',
          active: true,
        ),
        AppUser(
          uid: 'u2',
          name: 'Alpha Devotee',
          phone: '+912',
          role: UserRole.devotee,
          centreId: 'c1',
          teamId: 'Team A',
          active: true,
        ),
        AppUser(
          uid: 'u3',
          name: 'Beta Devotee',
          phone: '+913',
          role: UserRole.devotee,
          centreId: 'c1',
          teamId: 'Team B',
          active: true,
        ),
        AppUser(
          uid: 'u4',
          name: 'Zero Devotee',
          phone: '+914',
          role: UserRole.devotee,
          centreId: 'c1',
          active: true,
        ),
      ];

      const stats = [
        DailyStat(
          id: '2026-12-15_u1',
          centreId: 'c1',
          devoteeId: 'u1',
          devoteeName: 'Zara Devotee',
          dateKey: '2026-12-15',
          books: 18,
          sb: 18,
        ),
        DailyStat(
          id: '2026-12-15_u2',
          centreId: 'c1',
          devoteeId: 'u2',
          devoteeName: 'Alpha Devotee',
          dateKey: '2026-12-15',
          books: 18,
          bg: 18,
        ),
        DailyStat(
          id: '2026-12-15_u3',
          centreId: 'c1',
          devoteeId: 'u3',
          devoteeName: 'Beta Devotee',
          dateKey: '2026-12-15',
          books: 25,
          kb: 25,
        ),
      ];

      final board = LeaderboardAggregator.buildDevoteeBoard(
        users: users,
        stats: stats,
      );

      expect(board.length, 4);
      expect(board[0].name, 'Beta Devotee');
      expect(board[0].rank, 1);
      // Tie at 18 books: Alpha before Zara, both rank 2
      expect(board[1].name, 'Alpha Devotee');
      expect(board[1].rank, 2);
      expect(board[2].name, 'Zara Devotee');
      expect(board[2].rank, 2);
      // Next is rank 4 with 0 books
      expect(board[3].name, 'Zero Devotee');
      expect(board[3].rank, 4);
      expect(board[3].books, 0);

      final teamBoard = LeaderboardAggregator.buildTeamBoard(
        users: users,
        stats: stats,
      );
      expect(teamBoard.length, 2);
      expect(teamBoard[0].name, 'Team A');
      expect(teamBoard[0].books, 36);
      expect(teamBoard[1].name, 'Team B');
      expect(teamBoard[1].books, 25);
    });

    test('MilestoneHelper, Marathon countdown, and Announcement visibility', () {
      expect(MilestoneHelper.earnedMilestones(99), isEmpty);
      expect(MilestoneHelper.earnedMilestones(100), [100]);
      expect(MilestoneHelper.earnedMilestones(500), [100, 500]);
      expect(MilestoneHelper.earnedMilestones(1200), [100, 500, 1000]);

      const marathon = Marathon(
        id: 'm1',
        centreId: 'c1',
        name: 'December Marathon',
        startDateKey: '2026-12-01',
        endDateKey: '2026-12-31',
        centreTarget: 1000,
        active: true,
      );
      final ref = DateTime.utc(2026, 12, 15, 10, 0); // 2026-12-15 IST
      expect(marathon.daysRemaining(referenceNow: ref), 17);
      expect(marathon.isEnded(referenceNow: ref), isFalse);

      const teamAnnouncement = Announcement(
        id: 'a1',
        centreId: 'c1',
        title: 'Team Update',
        message: 'Meet at 5 PM',
        audience: AnnouncementAudience.team,
        teamId: 'Team A',
        readBy: ['u1'],
        createdByUid: 'admin',
        createdByName: 'Admin',
      );
      expect(
        teamAnnouncement.isVisibleTo(uid: 'u1', userTeamId: 'Team A'),
        isTrue,
      );
      expect(
        teamAnnouncement.isVisibleTo(uid: 'u2', userTeamId: 'Team B'),
        isFalse,
      );
      expect(teamAnnouncement.isUnreadBy('u1'), isFalse);
      expect(teamAnnouncement.isUnreadBy('u2'), isTrue);
    });

    test('StockGuard ensures stock never goes negative across receive/issue/adjust/return', () {
      const empty = StockItem(
        bookId: 'b1',
        centreId: 'c1',
        total: 0,
        issued: 0,
        available: 0,
      );

      final received = StockGuard.applyReceive(empty, 10);
      expect(received.total, 10);
      expect(received.available, 10);

      final issued = StockGuard.applyIssue(received, 7);
      expect(issued.issued, 7);
      expect(issued.available, 3);

      // Issuing more than available (3) throws insufficientStock
      expect(
        () => StockGuard.applyIssue(issued, 4),
        throwsA(
          isA<StockFailure>().having(
            (e) => e.code,
            'code',
            StockFailureCode.insufficientStock,
          ),
        ),
      );

      // Adjusting below issued throws insufficientStock
      expect(
        () => StockGuard.applyAdjust(issued, -4),
        throwsA(
          isA<StockFailure>().having(
            (e) => e.code,
            'code',
            StockFailureCode.insufficientStock,
          ),
        ),
      );

      // Return 2, Sold 5 -> total 5, issued 0, available 5
      final returned = StockGuard.applyReturn(
        issued,
        qtyReturned: 2,
        qtySold: 5,
      );
      expect(returned.total, 5);
      expect(returned.issued, 0);
      expect(returned.available, 5);
    });
  });
}

