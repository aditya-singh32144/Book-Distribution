import '../../auth/domain/app_user.dart';
import '../../sankirtan/domain/daily_stat.dart';

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.id,
    required this.name,
    required this.initials,
    this.photoUrl,
    required this.rank,
    required this.books,
    required this.sb,
    required this.kb,
    required this.bg,
    required this.medium,
    required this.small,
  });

  final String id;
  final String name;
  final String initials;
  final String? photoUrl;
  final int rank;
  final int books;
  final int sb;
  final int kb;
  final int bg;
  final int medium;
  final int small;
}

class _MutableSum {
  _MutableSum({
    required this.id,
    required this.name,
    required this.initials,
    this.photoUrl,
  });

  final String id;
  String name;
  String initials;
  String? photoUrl;
  int books = 0;
  int sb = 0;
  int kb = 0;
  int bg = 0;
  int medium = 0;
  int small = 0;

  void addStat(DailyStat s) {
    books += s.books;
    sb += s.sb;
    kb += s.kb;
    bg += s.bg;
    medium += s.medium;
    small += s.small;
  }
}

abstract final class LeaderboardAggregator {
  /// Builds a devotee leaderboard including 0-book devotees.
  /// Ties share the same rank and are sorted alphabetically within the tie.
  static List<LeaderboardEntry> buildDevoteeBoard({
    required List<AppUser> users,
    required List<DailyStat> stats,
  }) {
    final map = <String, _MutableSum>{};

    for (final u in users) {
      if (!u.active) continue;
      map[u.uid] = _MutableSum(
        id: u.uid,
        name: u.name,
        initials: u.initials,
        photoUrl: u.photoUrl,
      );
    }

    for (final s in stats) {
      final existing = map[s.devoteeId];
      if (existing != null) {
        existing.addStat(s);
      } else {
        final fallbackName = s.devoteeName.trim();
        final initials = fallbackName.isEmpty
            ? '?'
            : fallbackName.substring(0, 1).toUpperCase();
        final created = _MutableSum(
          id: s.devoteeId,
          name: fallbackName.isEmpty ? s.devoteeId : fallbackName,
          initials: initials,
        )..addStat(s);
        map[s.devoteeId] = created;
      }
    }

    return _sortAndRank(map.values.toList());
  }

  /// Builds a team leaderboard grouped by `user.teamId`.
  static List<LeaderboardEntry> buildTeamBoard({
    required List<AppUser> users,
    required List<DailyStat> stats,
  }) {
    final userTeam = <String, String>{};
    final map = <String, _MutableSum>{};

    for (final u in users) {
      final tid = u.teamId?.trim() ?? '';
      if (!u.active || tid.isEmpty) continue;
      userTeam[u.uid] = tid;
      map.putIfAbsent(
        tid,
        () => _MutableSum(
          id: tid,
          name: tid,
          initials: tid.substring(0, 1).toUpperCase(),
        ),
      );
    }

    for (final s in stats) {
      final tid = userTeam[s.devoteeId];
      if (tid == null) continue;
      map[tid]?.addStat(s);
    }

    return _sortAndRank(map.values.toList());
  }

  static List<LeaderboardEntry> _sortAndRank(List<_MutableSum> items) {
    items.sort((a, b) {
      final cmp = b.books.compareTo(a.books);
      if (cmp != 0) return cmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    final result = <LeaderboardEntry>[];
    var currentRank = 0;
    int? previousBooks;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (previousBooks == null || item.books != previousBooks) {
        currentRank = i + 1;
        previousBooks = item.books;
      }
      result.add(
        LeaderboardEntry(
          id: item.id,
          name: item.name,
          initials: item.initials,
          photoUrl: item.photoUrl,
          rank: currentRank,
          books: item.books,
          sb: item.sb,
          kb: item.kb,
          bg: item.bg,
          medium: item.medium,
          small: item.small,
        ),
      );
    }

    return result;
  }
}

