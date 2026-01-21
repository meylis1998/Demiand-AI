import 'package:intl/intl.dart';

/// Utility class for formatting values
abstract class Formatters {
  /// Formats a number as currency
  static String currency(
    num amount, {
    String symbol = r'$',
    int decimalDigits = 2,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Formats a number with thousand separators
  static String number(
    num value, {
    int decimalDigits = 0,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.decimalPattern(locale);
    if (decimalDigits > 0) {
      formatter.minimumFractionDigits = decimalDigits;
      formatter.maximumFractionDigits = decimalDigits;
    }
    return formatter.format(value);
  }

  /// Formats a number as percentage
  static String percentage(
    num value, {
    int decimalDigits = 0,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.percentPattern(locale);
    formatter.maximumFractionDigits = decimalDigits;
    return formatter.format(value);
  }

  /// Formats a number as compact (e.g., 1K, 1M)
  static String compact(num value, {String locale = 'en_US'}) {
    final formatter = NumberFormat.compact(locale: locale);
    return formatter.format(value);
  }

  /// Formats bytes to human readable size
  static String fileSize(int bytes, {int decimals = 1}) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
    final i = (bytes == 0) ? 0 : (bytes.bitLength - 1) ~/ 10;
    final size = bytes / (1 << (i * 10));
    return '${size.toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  /// Formats duration as HH:mm:ss or mm:ss
  static String duration(Duration duration, {bool showHours = false}) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (showHours || hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  /// Formats duration as human readable (e.g., "2h 30m")
  static String durationReadable(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    final parts = <String>[];
    if (hours > 0) parts.add('${hours}h');
    if (minutes > 0) parts.add('${minutes}m');
    if (seconds > 0 && hours == 0) parts.add('${seconds}s');

    return parts.isEmpty ? '0s' : parts.join(' ');
  }

  /// Formats a phone number
  static String phone(String number) {
    final cleaned = number.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length == 10) {
      return '(${cleaned.substring(0, 3)}) '
          '${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    } else if (cleaned.length == 11 && cleaned.startsWith('1')) {
      return '+1 (${cleaned.substring(1, 4)}) '
          '${cleaned.substring(4, 7)}-${cleaned.substring(7)}';
    }
    return number;
  }

  /// Masks a credit card number
  static String creditCard(String number) {
    final cleaned = number.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length < 4) return number;
    return '**** **** **** ${cleaned.substring(cleaned.length - 4)}';
  }

  /// Formats a string as title case
  static String titleCase(String text) {
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
        })
        .join(' ');
  }

  /// Truncates text with ellipsis
  static String truncate(String text, int maxLength, {String suffix = '...'}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Formats a list as comma-separated string
  static String list(
    List<String> items, {
    String separator = ', ',
    String lastSeparator = ' and ',
  }) {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.first;
    if (items.length == 2) return items.join(lastSeparator);

    final allButLast = items.sublist(0, items.length - 1);
    return '${allButLast.join(separator)}$lastSeparator${items.last}';
  }

  /// Pluralizes a word based on count
  static String pluralize(
    int count,
    String singular, {
    String? plural,
  }) {
    if (count == 1) return '$count $singular';
    return '$count ${plural ?? '${singular}s'}';
  }
}
