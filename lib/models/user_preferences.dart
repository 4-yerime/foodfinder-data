/// Settings the user chooses on the Preferences screen.
/// They are saved on the device and restored on the next launch.
class UserPreferences {
  final bool veganOnly;
  final double maxDistanceKm;

  const UserPreferences({this.veganOnly = false, this.maxDistanceKm = 5});

  UserPreferences copyWith({bool? veganOnly, double? maxDistanceKm}) {
    return UserPreferences(
      veganOnly: veganOnly ?? this.veganOnly,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
    );
  }
}
