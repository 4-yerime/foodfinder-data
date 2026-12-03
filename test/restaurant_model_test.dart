import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/models/restaurant.dart';
import 'package:foodfinder/repositories/restaurant_repository.dart';

void main() {
  group('Restaurant JSON parsing', () {
    test('converts valid JSON into Dart models', () {
      const json = '''
      [{"id": "a", "name": "Cantina", "category": "University canteen",
        "latitude": 40.27, "longitude": -7.50,
        "menu": [{"name": "Caldo verde", "type": "lunch", "vegan": true},
                 {"name": "Sopa de legumes", "type": "dinner"}]}]
      ''';
      final list = RestaurantRepository.parseRestaurants(json);

      expect(list, hasLength(1));
      expect(list.first.name, 'Cantina');
      expect(list.first.menu, hasLength(2));
      expect(list.first.hasVeganOption, isTrue);
      expect(list.first.servesMeal(MealType.dinner), isTrue);
      expect(list.first.menuSummary, 'Caldo verde, Sopa de legumes');
    });

    test('throws FormatException when required fields are missing', () {
      expect(
        () => Restaurant.fromJson({'id': 'x'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException when the root is not a list', () {
      expect(
        () => RestaurantRepository.parseRestaurants('{"id": "x"}'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
