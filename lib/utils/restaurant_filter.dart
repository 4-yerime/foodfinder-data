import 'dart:math';

import '../models/restaurant.dart';

/// The chips shown on the Home screen.
enum FoodFilter { all, closest, vegan, lunch, dinner }

extension FoodFilterLabel on FoodFilter {
  String get label => switch (this) {
    FoodFilter.all => 'All',
    FoodFilter.closest => 'Closest to me',
    FoodFilter.vegan => 'Vegan',
    FoodFilter.lunch => 'Lunch',
    FoodFilter.dinner => 'Dinner',
  };
}

/// Distance in metres between two coordinates (Haversine formula).
double distanceInMeters(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  double toRad(double deg) => deg * pi / 180;
  final dLat = toRad(lat2 - lat1);
  final dLng = toRad(lng2 - lng1);
  final a =
      sin(dLat / 2) * sin(dLat / 2) +
      cos(toRad(lat1)) * cos(toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return earthRadius * 2 * atan2(sqrt(a), sqrt(1 - a));
}

/// "450 m away" or "1.2 km away".
String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m away';
  return '${(meters / 1000).toStringAsFixed(1)} km away';
}

/// Pure function (no Flutter, no state): easy to unit test.
/// [distances] maps restaurant id -> metres from the user.
List<Restaurant> applyFilter({
  required List<Restaurant> restaurants,
  required FoodFilter filter,
  required Map<String, double> distances,
  bool veganOnly = false,
  double? maxDistanceKm,
}) {
  var result = restaurants.where((r) {
    if (veganOnly && !r.hasVeganOption) return false;
    final d = distances[r.id];
    if (maxDistanceKm != null && d != null && d > maxDistanceKm * 1000) {
      return false;
    }
    return switch (filter) {
      FoodFilter.vegan => r.hasVeganOption,
      FoodFilter.lunch => r.servesMeal(MealType.lunch),
      FoodFilter.dinner => r.servesMeal(MealType.dinner),
      FoodFilter.all || FoodFilter.closest => true,
    };
  }).toList();

  if (filter == FoodFilter.closest) {
    result.sort(
      (a, b) => (distances[a.id] ?? double.infinity).compareTo(
        distances[b.id] ?? double.infinity,
      ),
    );
  }
  return result;
}
