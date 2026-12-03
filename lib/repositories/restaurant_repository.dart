import 'dart:convert';

import '../models/restaurant.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

/// Where the data shown on screen came from.
enum DataSource { remote, cache, local }

class RestaurantLoadResult {
  final List<Restaurant> restaurants;
  final DataSource source;
  const RestaurantLoadResult(this.restaurants, this.source);
}

/// Decides where the menus come from. The UI never knows about HTTP or
/// storage; it only asks the repository for restaurants.
///
/// Order: 1) remote server  2) last saved copy (cache)  3) data bundled
/// with the app. This keeps the app usable when the server is down.
class RestaurantRepository {
  final ApiService api;
  final StorageService storage;
  final Future<String> Function() loadBundledJson;

  RestaurantRepository({
    required this.api,
    required this.storage,
    required this.loadBundledJson,
  });

  bool get hasRemoteServer => api.isConfigured;

  Future<RestaurantLoadResult> loadRestaurants() async {
    // 1) Remote (skipped when no server is configured)
    if (api.isConfigured) {
      try {
        final body = await api.fetchRestaurantsJson();
        final restaurants = parseRestaurants(body);
        await storage.saveCache(body);
        return RestaurantLoadResult(restaurants, DataSource.remote);
      } on ApiException {
        // Server unavailable: try the next source.
      } on FormatException {
        // Server sent invalid data: try the next source.
      }
    }

    // 2) Cache
    final cached = storage.readCache();
    if (cached != null) {
      try {
        return RestaurantLoadResult(parseRestaurants(cached), DataSource.cache);
      } on FormatException {
        // Corrupted cache: ignore it.
      }
    }

    // 3) Bundled data (if this also fails, the controller shows an error).
    final bundled = await loadBundledJson();
    return RestaurantLoadResult(parseRestaurants(bundled), DataSource.local);
  }

  /// Turns JSON text into a list of [Restaurant].
  static List<Restaurant> parseRestaurants(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const FormatException('Expected a list of restaurants');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Restaurant.fromJson)
        .toList();
  }
}
