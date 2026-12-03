import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/models/restaurant.dart';
import 'package:foodfinder/utils/restaurant_filter.dart';
import 'package:foodfinder/utils/validators.dart';

Restaurant _r(String id, List<Meal> menu) => Restaurant(
  id: id,
  name: id,
  category: '',
  address: '',
  openingHours: '',
  phone: '',
  image: '',
  latitude: 0,
  longitude: 0,
  menu: menu,
);

void main() {
  final canteen = _r('canteen', const [
    Meal(name: 'Sopa de legumes', type: MealType.lunch, isVegan: true),
  ]);
  final seafood = _r('seafood', const [
    Meal(name: 'Arroz de marisco', type: MealType.dinner),
  ]);
  final bakery = _r('bakery', const [
    Meal(name: 'Bifana', type: MealType.lunch),
  ]);
  final all = [canteen, seafood, bakery];
  final distances = {'canteen': 450.0, 'seafood': 800.0, 'bakery': 200.0};

  group('applyFilter', () {
    test('Vegan keeps only places with a vegan dish', () {
      final result = applyFilter(
        restaurants: all,
        filter: FoodFilter.vegan,
        distances: distances,
      );
      expect(result.map((r) => r.id), ['canteen']);
    });

    test('Dinner keeps only places that serve dinner', () {
      final result = applyFilter(
        restaurants: all,
        filter: FoodFilter.dinner,
        distances: distances,
      );
      expect(result.map((r) => r.id), ['seafood']);
    });

    test('Closest sorts by distance, nearest first', () {
      final result = applyFilter(
        restaurants: all,
        filter: FoodFilter.closest,
        distances: distances,
      );
      expect(result.map((r) => r.id), ['bakery', 'canteen', 'seafood']);
    });

    test('maxDistanceKm hides places that are too far', () {
      final result = applyFilter(
        restaurants: all,
        filter: FoodFilter.all,
        distances: distances,
        maxDistanceKm: 0.5,
      );
      expect(result.map((r) => r.id), ['canteen', 'bakery']);
    });
  });

  group('distance helpers', () {
    test('formatDistance uses metres below 1 km and km above', () {
      expect(formatDistance(450), '450 m away');
      expect(formatDistance(1234), '1.2 km away');
    });

    test('distanceInMeters is about 111 km for 1 degree of latitude', () {
      final d = distanceInMeters(40, -7.5, 41, -7.5);
      expect(d, closeTo(111195, 100));
    });
  });

  group('validateMaxDistance', () {
    test('accepts valid values (also with a comma)', () {
      expect(validateMaxDistance('2.5'), isNull);
      expect(validateMaxDistance('2,5'), isNull);
    });

    test('rejects empty, non-numeric and out-of-range values', () {
      expect(validateMaxDistance(''), isNotNull);
      expect(validateMaxDistance('abc'), isNotNull);
      expect(validateMaxDistance('-5'), isNotNull);
      expect(validateMaxDistance('50'), isNotNull);
    });
  });
}
