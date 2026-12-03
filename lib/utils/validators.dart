/// Validates the "Maximum distance" field on the Preferences form.
/// Returns an error message, or null when the value is valid.
String? validateMaxDistance(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a distance';
  }
  final number = double.tryParse(value.trim().replaceAll(',', '.'));
  if (number == null) {
    return 'Enter a valid number, e.g. 2.5';
  }
  if (number < 0.1 || number > 20) {
    return 'Distance must be between 0.1 and 20 km';
  }
  return null;
}

/// Reads the field value after validation passed ("2,5" -> 2.5).
double parseDistance(String value) =>
    double.parse(value.trim().replaceAll(',', '.'));

const int maxReviewLength = 200;

/// Review stars must be chosen (1-5).
String? validateStars(int stars) {
  if (stars < 1 || stars > 5) return 'Choose a rating from 1 to 5 stars';
  return null;
}

/// The note is optional, but limited in length and not only spaces.
String? validateReviewNote(String? value) {
  final text = value ?? '';
  if (text.isNotEmpty && text.trim().isEmpty) {
    return 'The note cannot be only spaces';
  }
  if (text.trim().length > maxReviewLength) {
    return 'Maximum $maxReviewLength characters';
  }
  return null;
}
