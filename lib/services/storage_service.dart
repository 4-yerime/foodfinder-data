import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/personal_review.dart';
import '../models/user_preferences.dart';

/// Everything saved on the device lives here (key-value storage).
/// No personal or sensitive data is stored: only favourites, settings,
/// the user's own reviews and a copy of the last downloaded menus (cache).
class StorageService {
  static const _favoritesKey = 'favorites';
  static const _veganOnlyKey = 'pref_vegan_only';
  static const _maxDistanceKey = 'pref_max_distance_km';
  static const _cacheKey = 'restaurants_cache';
  static const _reviewPrefix = 'review_';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> create() async {
    return StorageService(await SharedPreferences.getInstance());
  }

  Set<String> loadFavorites() =>
      (_prefs.getStringList(_favoritesKey) ?? const []).toSet();

  Future<void> saveFavorites(Set<String> ids) =>
      _prefs.setStringList(_favoritesKey, ids.toList());

  UserPreferences loadPreferences() {
    const defaults = UserPreferences();
    return UserPreferences(
      veganOnly: _prefs.getBool(_veganOnlyKey) ?? defaults.veganOnly,
      maxDistanceKm:
          _prefs.getDouble(_maxDistanceKey) ?? defaults.maxDistanceKm,
    );
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    await _prefs.setBool(_veganOnlyKey, preferences.veganOnly);
    await _prefs.setDouble(_maxDistanceKey, preferences.maxDistanceKm);
  }

  /// All saved reviews, by restaurant id. Corrupted entries are skipped.
  Map<String, PersonalReview> loadReviews() {
    final result = <String, PersonalReview>{};
    for (final key in _prefs.getKeys()) {
      if (!key.startsWith(_reviewPrefix)) continue;
      try {
        final json = jsonDecode(_prefs.getString(key) ?? '');
        result[key.substring(_reviewPrefix.length)] = PersonalReview.fromJson(
          json as Map<String, dynamic>,
        );
      } on FormatException {
        // skip invalid entry
      } on TypeError {
        // skip invalid entry
      }
    }
    return result;
  }

  Future<void> saveReview(String restaurantId, PersonalReview review) => _prefs
      .setString('$_reviewPrefix$restaurantId', jsonEncode(review.toJson()));

  Future<void> deleteReview(String restaurantId) =>
      _prefs.remove('$_reviewPrefix$restaurantId');

  String? readCache() => _prefs.getString(_cacheKey);

  Future<void> saveCache(String json) => _prefs.setString(_cacheKey, json);
}
