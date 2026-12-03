/// The user's own rating and note for a place. Stored only on this device.
class PersonalReview {
  final int stars; // 1..5
  final String note;
  final DateTime date;

  const PersonalReview({
    required this.stars,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'stars': stars,
    'note': note,
    'date': date.toIso8601String(),
  };

  factory PersonalReview.fromJson(Map<String, dynamic> json) {
    final stars = json['stars'];
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    if (stars is! int || stars < 1 || stars > 5 || date == null) {
      throw const FormatException('Invalid review');
    }
    return PersonalReview(
      stars: stars,
      note: json['note'] as String? ?? '',
      date: date,
    );
  }
}
