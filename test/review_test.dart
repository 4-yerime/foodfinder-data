import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/models/personal_review.dart';
import 'package:foodfinder/models/restaurant.dart';
import 'package:foodfinder/utils/validators.dart';

void main() {
  group('PersonalReview', () {
    test('survives a save/load round trip (toJson -> fromJson)', () {
      final review = PersonalReview(
        stars: 4,
        note: 'Big portions',
        date: DateTime(2026, 12, 1, 13, 30),
      );
      final restored = PersonalReview.fromJson(review.toJson());
      expect(restored.stars, 4);
      expect(restored.note, 'Big portions');
      expect(restored.date, review.date);
    });

    test('rejects stars outside 1..5', () {
      expect(
        () => PersonalReview.fromJson({
          'stars': 9,
          'note': '',
          'date': '2026-12-01T00:00:00.000',
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('review validation', () {
    test('stars must be chosen', () {
      expect(validateStars(0), isNotNull);
      expect(validateStars(3), isNull);
    });

    test('note is optional but limited', () {
      expect(validateReviewNote(''), isNull);
      expect(validateReviewNote('   '), isNotNull);
      expect(validateReviewNote('a' * (maxReviewLength + 1)), isNotNull);
    });
  });

  group('prices', () {
    test('cheapestPrice ignores meals without a price', () {
      const r = Restaurant(
        id: 'x',
        name: 'x',
        category: '',
        address: '',
        openingHours: '',
        phone: '',
        image: '',
        latitude: 0,
        longitude: 0,
        menu: [
          Meal(name: 'a', type: MealType.lunch, price: 8.5),
          Meal(name: 'b', type: MealType.lunch, price: 2.95),
          Meal(name: 'c', type: MealType.dinner),
        ],
      );
      expect(r.cheapestPrice, 2.95);
      expect(formatPrice(2.95), '€2.95');
    });
  });
}
