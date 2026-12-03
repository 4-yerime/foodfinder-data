import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../models/restaurant.dart';
import '../theme.dart';
import '../utils/restaurant_filter.dart';
import '../widgets/filter_chips.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/restaurant_map.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';

/// Figma screen 1: "FoodFinder Covilhã — Nearby daily menus".
class HomeScreen extends StatelessWidget {
  final RestaurantController controller;
  const HomeScreen({super.key, required this.controller});

  void _openDetail(BuildContext context, Restaurant restaurant) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            DetailScreen(controller: controller, restaurant: restaurant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final visible = controller.visibleRestaurants;
        return SafeArea(
          child: RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(
                  'FoodFinder Covilhã',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Daily menus. Local favourites.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                ..._banners(),
                RestaurantMap(
                  restaurants: visible,
                  userLocation: controller.location,
                  onRestaurantTap: (r) => _openDetail(context, r),
                ),
                const SizedBox(height: 12),
                FilterChips(
                  selected: controller.filter,
                  onSelected: controller.setFilter,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Nearby today',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (controller.status == LoadStatus.success)
                      Text(
                        '${visible.length} places',
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._body(context, visible),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _banners() {
    return [
      if (controller.location?.message != null)
        InfoBanner(
          icon: Icons.location_off,
          text: controller.location!.message!,
        ),
      if (controller.status == LoadStatus.success &&
          controller.isShowingOfflineData)
        const InfoBanner(
          icon: Icons.cloud_off,
          text:
              'Menu server unavailable. Showing saved menus — '
              'pull down to refresh.',
        ),
    ];
  }

  List<Widget> _body(BuildContext context, List<Restaurant> visible) {
    switch (controller.status) {
      case LoadStatus.loading:
        return const [LoadingView()];
      case LoadStatus.error:
        return [
          ErrorView(
            message: controller.errorMessage ?? 'Unknown error',
            onRetry: controller.load,
          ),
        ];
      case LoadStatus.success:
        if (visible.isEmpty) {
          return [
            EmptyView(
              icon: Icons.search_off,
              title: 'No places match',
              message:
                  'Try another filter or increase the maximum '
                  'distance in Preferences.',
              actionLabel: 'Show all',
              onAction: () => controller.setFilter(
                controller.filter == FoodFilter.all
                    ? FoodFilter.closest
                    : FoodFilter.all,
              ),
            ),
          ];
        }
        return [
          for (final r in visible)
            RestaurantCard(
              restaurant: r,
              distanceMeters: controller.distanceTo(r.id),
              isFavorite: controller.isFavorite(r.id),
              onTap: () => _openDetail(context, r),
              onFavoriteTap: () => controller.toggleFavorite(r.id),
            ),
        ];
    }
  }
}
