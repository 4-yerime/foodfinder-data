/// Meal types served by a restaurant. Used by the Lunch / Dinner filters.
enum MealType { lunch, dinner }

/// One dish on today's menu.
class Meal {
  final String name;
  final MealType type;
  final bool isVegan;
  final double? price;

  const Meal({
    required this.name,
    required this.type,
    this.isVegan = false,
    this.price,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    if (name is! String || name.isEmpty) {
      throw const FormatException('Meal without a name');
    }
    final price = json['price'];
    return Meal(
      name: name,
      type: json['type'] == 'dinner' ? MealType.dinner : MealType.lunch,
      isVegan: json['vegan'] == true,
      price: price is num ? price.toDouble() : null,
    );
  }
}

/// A place that serves food (canteen, restaurant, cafe) with today's menu.
class Restaurant {
  final String id;
  final String name;
  final String category;
  final String address;
  final String openingHours;
  final String phone;
  final String image;
  final double latitude;
  final double longitude;
  final double? rating;
  final int reviewCount;
  final List<Meal> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.openingHours,
    required this.phone,
    required this.image,
    required this.latitude,
    required this.longitude,
    required this.menu,
    this.rating,
    this.reviewCount = 0,
  });

  /// Converts one JSON object into a Dart object.
  /// Throws [FormatException] if a required field is missing, so bad data
  /// never reaches the UI.
  factory Restaurant.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final lat = json['latitude'];
    final lng = json['longitude'];
    if (id is! String || name is! String || lat is! num || lng is! num) {
      throw const FormatException('Restaurant is missing required fields');
    }
    final menuJson = json['menu'];
    final rating = json['rating'];
    final reviewCount = json['reviewCount'];
    return Restaurant(
      id: id,
      name: name,
      category: json['category'] as String? ?? 'Restaurant',
      address: json['address'] as String? ?? '',
      openingHours: json['openingHours'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      image: json['image'] as String? ?? '',
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
      rating: rating is num ? rating.toDouble() : null,
      reviewCount: reviewCount is int ? reviewCount : 0,
      menu: menuJson is List
          ? menuJson
                .whereType<Map<String, dynamic>>()
                .map(Meal.fromJson)
                .toList()
          : const [],
    );
  }

  bool get hasVeganOption => menu.any((meal) => meal.isVegan);

  bool servesMeal(MealType type) => menu.any((meal) => meal.type == type);

  List<Meal> mealsOf(MealType type) =>
      menu.where((meal) => meal.type == type).toList();

  /// Short text for the list card, e.g. "Caldo verde, Bacalhau".
  String get menuSummary => menu.map((meal) => meal.name).join(', ');

  /// Cheapest dish today, used on the card ("from €2.95").
  double? get cheapestPrice {
    final prices = menu.map((m) => m.price).whereType<double>();
    if (prices.isEmpty) return null;
    return prices.reduce((a, b) => a < b ? a : b);
  }
}

/// "€2.95"
String formatPrice(double price) => '€${price.toStringAsFixed(2)}';
