import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/restaurant.dart';
import '../services/location_service.dart';
import '../theme.dart';

/// OpenStreetMap with one pin per restaurant and a blue dot for the user.
/// OpenStreetMap needs no API key, so there is no secret in the app.
class RestaurantMap extends StatelessWidget {
  final List<Restaurant> restaurants;
  final LocationResult? userLocation;
  final ValueChanged<Restaurant> onRestaurantTap;

  const RestaurantMap({
    super.key,
    required this.restaurants,
    required this.userLocation,
    required this.onRestaurantTap,
  });

  @override
  Widget build(BuildContext context) {
    final user = userLocation;
    final center = user != null
        ? LatLng(user.latitude, user.longitude)
        : const LatLng(
            LocationService.campusLatitude,
            LocationService.campusLongitude,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 220,
        child: FlutterMap(
          options: MapOptions(initialCenter: center, initialZoom: 14.5),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'pt.ubi.foodfinder',
            ),
            MarkerLayer(
              markers: [
                for (final r in restaurants)
                  Marker(
                    point: LatLng(r.latitude, r.longitude),
                    width: 40,
                    height: 40,
                    child: Semantics(
                      button: true,
                      label: 'Open ${r.name}',
                      child: GestureDetector(
                        onTap: () => onRestaurantTap(r),
                        child: const Icon(
                          Icons.location_on,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                if (user != null && !user.isFallback)
                  Marker(
                    point: LatLng(user.latitude, user.longitude),
                    width: 18,
                    height: 18,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
              ],
            ),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
