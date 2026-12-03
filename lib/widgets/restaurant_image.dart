import 'package:flutter/material.dart';

/// Shows a bundled asset or a network image. If the image is missing or
/// fails to load, it shows a coloured illustration based on the category
/// (no crash, no red error box).
class RestaurantImage extends StatelessWidget {
  final String source;
  final String category;
  final double width;
  final double height;

  const RestaurantImage({
    super.key,
    required this.source,
    required this.width,
    required this.height,
    this.category = '',
  });

  /// Icon and colours chosen from words in the category.
  (IconData, Color, Color) _style() {
    final c = category.toLowerCase();
    if (c.contains('seafood')) {
      return (Icons.set_meal, const Color(0xFFFFE3DC), const Color(0xFFD9480F));
    }
    if (c.contains('vegan')) {
      return (Icons.eco, const Color(0xFFDDF5E3), const Color(0xFF2B8A3E));
    }
    if (c.contains('bakery')) {
      return (
        Icons.bakery_dining,
        const Color(0xFFFFF0C2),
        const Color(0xFFE67700),
      );
    }
    if (c.contains('canteen')) {
      return (
        Icons.lunch_dining,
        const Color(0xFFDDEBFF),
        const Color(0xFF1C64D9),
      );
    }
    return (
      Icons.dinner_dining,
      const Color(0xFFF1E6FF),
      const Color(0xFF7048E8),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (icon, background, foreground) = _style();
    Widget placeholder(BuildContext _, Object _, StackTrace? _) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [background, Color.lerp(background, foreground, 0.25)!],
        ),
      ),
      child: Icon(icon, color: foreground, size: (height * 0.4).clamp(24, 72)),
    );

    if (source.startsWith('http')) {
      return Image.network(
        source,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: placeholder,
      );
    }
    return Image.asset(
      source,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: placeholder,
    );
  }
}
