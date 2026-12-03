import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/models/restaurant.dart';
import 'package:foodfinder/widgets/restaurant_card.dart';
import 'package:foodfinder/widgets/state_views.dart';

const _restaurant = Restaurant(
  id: 'sabores-do-mar',
  name: 'Sabores do Mar',
  category: 'Seafood',
  address: '',
  openingHours: '',
  phone: '',
  image: '',
  latitude: 40.28,
  longitude: -7.50,
  menu: [Meal(name: 'Polvo a lagareiro', type: MealType.dinner)],
);

void main() {
  testWidgets('RestaurantCard shows data and reacts to the heart button', (
    tester,
  ) async {
    var favoriteTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RestaurantCard(
            restaurant: _restaurant,
            distanceMeters: 800,
            isFavorite: false,
            onTap: () {},
            onFavoriteTap: () => favoriteTaps++,
          ),
        ),
      ),
    );

    expect(find.text('Sabores do Mar'), findsOneWidget);
    expect(find.text('800 m away'), findsOneWidget);
    expect(find.text('Today: Polvo a lagareiro'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    expect(favoriteTaps, 1);
  });

  testWidgets('ErrorView shows a retry button that calls onRetry', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(message: 'Offline', onRetry: () => retried = true),
        ),
      ),
    );

    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
