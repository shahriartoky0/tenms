/// Form validators returning an error message or null. Compose with [all].
abstract final class Validators {
  static String? required(
    String? v, {
    String message = 'This field is required',
  }) => (v == null || v.trim().isEmpty) ? message : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return null; // combine with [required]
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
        ? null
        : 'Enter a valid email';
  }

  static String? minLength(String? v, int min) =>
      (v != null && v.isNotEmpty && v.length < min)
      ? 'Must be at least $min characters'
      : null;

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final digits = v.replaceAll(RegExp(r'[^\d]'), '');
    return digits.length < 7 || digits.length > 15
        ? 'Enter a valid phone number'
        : null;
  }

  /// Runs [validators] in order and returns the first error.
  static String? Function(String?) all(
    List<String? Function(String?)> validators,
  ) => (v) {
    for (final validate in validators) {
      final error = validate(v);
      if (error != null) return error;
    }
    return null;
  };
}
