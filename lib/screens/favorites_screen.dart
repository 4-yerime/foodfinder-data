import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';

/// Figma screen 2: the user's saved places (stored on the device).
class FavoritesScreen extends StatelessWidget {
  final RestaurantController controller;
  const FavoritesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final favorites = controller.favoriteRestaurants;
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text(
                'Favourites',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              if (controller.status == LoadStatus.loading)
                const LoadingView()
              else if (favorites.isEmpty)
                const EmptyView(
                  icon: Icons.favorite_border,
                  title: 'No favourites yet',
                  message: 'Tap the heart on a place to save it here.',
                )
              else
                for (final r in favorites)
                  RestaurantCard(
                    restaurant: r,
                    distanceMeters: controller.distanceTo(r.id),
                    isFavorite: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            DetailScreen(controller: controller, restaurant: r),
                      ),
                    ),
                    onFavoriteTap: () => controller.toggleFavorite(r.id),
                  ),
            ],
          ),
        );
      },
    );
  }
}
