import 'package:flutter/foundation.dart';

import '../models/personal_review.dart';
import '../models/restaurant.dart';
import '../models/user_preferences.dart';
import '../repositories/restaurant_repository.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../utils/restaurant_filter.dart';

enum LoadStatus { loading, success, error }

/// Holds the app state (list, filter, favourites, preferences, reviews,
/// location) and tells the screens to rebuild with notifyListeners().
/// Screens only read from here and call its methods.
class RestaurantController extends ChangeNotifier {
  final RestaurantRepository _repository;
  final StorageService _storage;
  final LocationService _location;

  RestaurantController({
    required RestaurantRepository repository,
    required StorageService storage,
    required LocationService location,
  }) : _repository = repository,
       _storage = storage,
       _location = location;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;
  DataSource? source;
  LocationResult? location;
  FoodFilter filter = FoodFilter.all;
  UserPreferences preferences = const UserPreferences();

  List<Restaurant> _restaurants = [];
  Set<String> _favoriteIds = {};
  Map<String, PersonalReview> _reviews = {};
  final Map<String, double> _distances = {};

  /// Restores saved favourites, preferences and reviews (before first frame).
  void restoreSavedState() {
    _favoriteIds = _storage.loadFavorites();
    preferences = _storage.loadPreferences();
    _reviews = _storage.loadReviews();
  }

  /// Loads menus and the user's position. Also used by "Try again".
  Future<void> load() async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();
    try {
      final result = await _repository.loadRestaurants();
      _restaurants = result.restaurants;
      source = result.source;
      location = await _location.getCurrentLocation();
      _updateDistances();
      status = LoadStatus.success;
    } catch (_) {
      status = LoadStatus.error;
      errorMessage =
          'We could not load today\'s menus. '
          'Check your connection and try again.';
    }
    notifyListeners();
  }

  void _updateDistances() {
    final loc = location;
    if (loc == null) return;
    _distances
      ..clear()
      ..addEntries(
        _restaurants.map(
          (r) => MapEntry(
            r.id,
            distanceInMeters(
              loc.latitude,
              loc.longitude,
              r.latitude,
              r.longitude,
            ),
          ),
        ),
      );
  }

  /// True only when a menu server is configured but could not be reached.
  bool get isShowingOfflineData =>
      _repository.hasRemoteServer && source != DataSource.remote;

  List<Restaurant> get allRestaurants => List.unmodifiable(_restaurants);

  /// The list shown on Home after chips + saved preferences are applied.
  List<Restaurant> get visibleRestaurants => applyFilter(
    restaurants: _restaurants,
    filter: filter,
    distances: _distances,
    veganOnly: preferences.veganOnly,
    maxDistanceKm: preferences.maxDistanceKm,
  );

  List<Restaurant> get favoriteRestaurants =>
      _restaurants.where((r) => _favoriteIds.contains(r.id)).toList();

  double? distanceTo(String id) => _distances[id];

  bool isFavorite(String id) => _favoriteIds.contains(id);

  PersonalReview? reviewFor(String id) => _reviews[id];

  void setFilter(FoodFilter value) {
    filter = value;
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    if (!_favoriteIds.remove(id)) _favoriteIds.add(id);
    notifyListeners();
    await _storage.saveFavorites(_favoriteIds);
  }

  Future<void> clearFavorites() async {
    _favoriteIds.clear();
    notifyListeners();
    await _storage.saveFavorites(_favoriteIds);
  }

  Future<void> saveReview(String id, PersonalReview review) async {
    _reviews[id] = review;
    notifyListeners();
    await _storage.saveReview(id, review);
  }

  Future<void> deleteReview(String id) async {
    _reviews.remove(id);
    notifyListeners();
    await _storage.deleteReview(id);
  }

  Future<void> updatePreferences(UserPreferences value) async {
    preferences = value;
    notifyListeners();
    await _storage.savePreferences(value);
  }
}
