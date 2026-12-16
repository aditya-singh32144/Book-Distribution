import 'package:shared_preferences/shared_preferences.dart';

/// Persists recently used book IDs and recent locations locally.
class RecentEntryPrefs {
  RecentEntryPrefs(this._prefs);

  final SharedPreferences? _prefs;

  static const _kRecentBooksKey = 'recent_book_ids';
  static const _kRecentLocationsKey = 'recent_locations';

  List<String> getRecentBookIds() {
    return _prefs?.getStringList(_kRecentBooksKey) ?? const [];
  }

  Future<void> recordRecentBookIds(List<String> bookIds) async {
    if (_prefs == null || bookIds.isEmpty) return;
    final current = List<String>.from(getRecentBookIds());
    for (final id in bookIds.reversed) {
      current.remove(id);
      current.insert(0, id);
    }
    await _prefs.setStringList(_kRecentBooksKey, current.take(15).toList());
  }

  List<String> getRecentLocations() {
    return _prefs?.getStringList(_kRecentLocationsKey) ?? const [];
  }

  Future<void> recordRecentLocation(String? location) async {
    final trimmed = location?.trim() ?? '';
    if (_prefs == null || trimmed.isEmpty) return;
    final current = List<String>.from(getRecentLocations());
    current.remove(trimmed);
    current.insert(0, trimmed);
    await _prefs.setStringList(_kRecentLocationsKey, current.take(8).toList());
  }
}

