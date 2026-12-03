import 'package:flutter/material.dart';

import '../models/restaurant.dart';
import '../theme.dart';
import '../utils/restaurant_filter.dart';
import 'restaurant_image.dart';

/// One card of the "Nearby today" list (same layout as in Figma).
class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final double? distanceMeters;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.distanceMeters,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final distance = distanceMeters;
    final rating = restaurant.rating;
    final price = restaurant.cheapestPrice;
    const muted = TextStyle(fontSize: 12, color: AppColors.textMuted);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: RestaurantImage(
                  source: restaurant.image,
                  category: restaurant.category,
                  width: 90,
                  height: 110,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.category,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      restaurant.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    // Rating · distance · price, wraps on small screens.
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (rating != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 2),
                              Text(rating.toStringAsFixed(1), style: muted),
                            ],
                          ),
                        if (distance != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.place_outlined,
                                size: 14,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 2),
                              Text(formatDistance(distance), style: muted),
                            ],
                          ),
                        if (price != null)
                          Text('from ${formatPrice(price)}', style: muted),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Today: ${restaurant.menuSummary}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavoriteTap,
                tooltip: isFavorite
                    ? 'Remove ${restaurant.name} from favourites'
                    : 'Add ${restaurant.name} to favourites',
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
