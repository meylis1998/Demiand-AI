/// Extension methods on String
extension StringExtensions on String {
  /// Capitalizes the first letter
  String get capitalized {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes the first letter of each word
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalized).join(' ');
  }

  /// Converts to camelCase
  String get camelCase {
    if (isEmpty) return this;
    final words = split(RegExp(r'[\s_-]'));
    return words.first.toLowerCase() +
        words.skip(1).map((w) => w.capitalized).join();
  }

  /// Converts to snake_case
  String get snakeCase {
    if (isEmpty) return this;
    return replaceAllMapped(
      RegExp('([A-Z])'),
      (match) => '_${match.group(1)!.toLowerCase()}',
    ).replaceAll(RegExp('^_'), '');
  }

  /// Returns true if the string is a valid email
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Returns true if the string is a valid phone number
  bool get isValidPhone {
    final phoneRegex = RegExp(r'^\+?[\d\s\-()]{10,}$');
    return phoneRegex.hasMatch(this);
  }

  /// Returns true if the string is a valid URL
  bool get isValidUrl {
    try {
      final uri = Uri.parse(this);
      return uri.hasScheme && uri.hasAuthority;
    } catch (_) {
      return false;
    }
  }

  /// Returns true if the string contains only digits
  bool get isNumeric {
    return RegExp(r'^\d+$').hasMatch(this);
  }

  /// Returns true if the string contains only letters
  bool get isAlphabetic {
    return RegExp(r'^[a-zA-Z]+$').hasMatch(this);
  }

  /// Returns true if the string contains only letters and digits
  bool get isAlphanumeric {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(this);
  }

  /// Truncates the string to the specified length
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Removes all whitespace
  String get removeWhitespace {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Returns null if the string is empty
  String? get nullIfEmpty {
    return isEmpty ? null : this;
  }

  /// Parses the string as an integer, or returns null
  int? toIntOrNull() {
    return int.tryParse(this);
  }

  /// Parses the string as a double, or returns null
  double? toDoubleOrNull() {
    return double.tryParse(this);
  }

  /// Returns the initials of the string (first letter of each word)
  String get initials {
    if (isEmpty) return '';
    return split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase())
        .take(2)
        .join();
  }

  /// Masks the string, showing only the last n characters
  String mask({int visibleChars = 4, String maskChar = '*'}) {
    if (length <= visibleChars) return this;
    final masked = maskChar * (length - visibleChars);
    return masked + substring(length - visibleChars);
  }

  /// Returns the string with HTML tags removed
  String get stripHtml {
    return replaceAll(RegExp('<[^>]*>'), '');
  }
}

/// Extension methods on nullable String
extension NullableStringExtensions on String? {
  /// Returns true if the string is null or empty
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Returns true if the string is not null and not empty
  bool get isNotNullOrEmpty => !isNullOrEmpty;

  /// Returns the string or a default value if null or empty
  String orDefault(String defaultValue) {
    return isNullOrEmpty ? defaultValue : this!;
  }
}
