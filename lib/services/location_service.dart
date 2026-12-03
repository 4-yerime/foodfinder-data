import 'package:geolocator/geolocator.dart';

/// Result of asking for the user's position. When the real position is not
/// available we fall back to the UBI campus and explain why in [message].
class LocationResult {
  final double latitude;
  final double longitude;
  final bool isFallback;
  final String? message;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    this.isFallback = false,
    this.message,
  });
}

class LocationService {
  // UBI (Pólo I), used when location is off or the permission is refused.
  static const double campusLatitude = 40.2777;
  static const double campusLongitude = -7.5097;

  LocationResult _fallback(String message) => LocationResult(
    latitude: campusLatitude,
    longitude: campusLongitude,
    isFallback: true,
    message: message,
  );

  Future<LocationResult> getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _fallback(
          'Location is turned off. Showing distances from UBI campus.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _fallback(
          'Location permission denied. Showing distances from UBI campus.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      return _fallback(
        'Could not get your location. Showing distances from UBI campus.',
      );
    }
  }
}
