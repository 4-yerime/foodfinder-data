import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/restaurant_controller.dart';
import '../models/personal_review.dart';
import '../models/restaurant.dart';
import '../theme.dart';
import '../utils/restaurant_filter.dart';
import '../widgets/restaurant_image.dart';
import '../widgets/review_sheet.dart';

/// Detail page: photo, rating, hours, address, today's lunch/dinner menu
/// with prices, and the user's own review.
class DetailScreen extends StatelessWidget {
  final RestaurantController controller;
  final Restaurant restaurant;

  const DetailScreen({
    super.key,
    required this.controller,
    required this.restaurant,
  });

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    bool ok;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // e.g. no app installed that can open this link
      ok = false;
    }
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No app available for this action')),
      );
    }
  }

  Future<void> _editReview(
    BuildContext context,
    PersonalReview? current,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final review = await ReviewSheet.show(
      context,
      restaurantName: restaurant.name,
      initial: current,
    );
    if (review == null) return; // cancelled
    await controller.saveReview(restaurant.id, review);
    messenger.showSnackBar(const SnackBar(content: Text('Review saved')));
  }

  Future<void> _deleteReview(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete your review?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.deleteReview(restaurant.id);
  }

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isFav = controller.isFavorite(r.id);
        final distance = controller.distanceTo(r.id);
        final review = controller.reviewFor(r.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(r.name, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : null,
                ),
                onPressed: () => controller.toggleFavorite(r.id),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: LayoutBuilder(
                  builder: (context, c) => RestaurantImage(
                    source: r.image,
                    category: r.category,
                    width: c.maxWidth,
                    height: 200,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                r.category,
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 4),
              Text(r.name, style: Theme.of(context).textTheme.headlineSmall),
              if (r.rating != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${r.rating!.toStringAsFixed(1)}  ·  '
                      '${r.reviewCount} ratings',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _InfoRow(icon: Icons.schedule, text: r.openingHours),
              _InfoRow(icon: Icons.place_outlined, text: r.address),
              if (distance != null)
                _InfoRow(
                  icon: Icons.directions_walk,
                  text: formatDistance(distance),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _open(
                        context,
                        Uri.parse(
                          'https://www.openstreetmap.org/?mlat='
                          '${r.latitude}&mlon=${r.longitude}#map=18/'
                          '${r.latitude}/${r.longitude}',
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Directions'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: r.phone.isEmpty
                          ? null
                          : () => _open(
                              context,
                              Uri(
                                scheme: 'tel',
                                path: r.phone.replaceAll(' ', ''),
                              ),
                            ),
                      icon: const Icon(Icons.call_outlined),
                      label: const Text('Call'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _MenuSection(title: 'Lunch', meals: r.mealsOf(MealType.lunch)),
              _MenuSection(title: 'Dinner', meals: r.mealsOf(MealType.dinner)),
              const Divider(height: 32),
              _ReviewSection(
                review: review,
                onEdit: () => _editReview(context, review),
                onDelete: () => _deleteReview(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<Meal> meals;
  const _MenuSection({required this.title, required this.meals});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          if (meals.isEmpty)
            const Text(
              'Not served today',
              style: TextStyle(color: AppColors.textMuted),
            )
          else
            for (final meal in meals)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  meal.isVegan ? Icons.eco : Icons.restaurant_menu,
                  size: 20,
                  color: meal.isVegan ? Colors.green : null,
                ),
                title: Text(meal.name),
                subtitle: meal.isVegan ? const Text('Vegan') : null,
                trailing: meal.price == null
                    ? null
                    : Text(
                        formatPrice(meal.price!),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
        ],
      ),
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final PersonalReview? review;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReviewSection({
    required this.review,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final r = review;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your review', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        const Text(
          'Private — saved only on this phone.',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        if (r == null)
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('Add your review'),
          )
        else ...[
          Semantics(
            label: '${r.stars} out of 5 stars',
            child: Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  Icon(
                    i <= r.stars ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 22,
                  ),
              ],
            ),
          ),
          if (r.note.isNotEmpty) ...[const SizedBox(height: 6), Text(r.note)],
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
