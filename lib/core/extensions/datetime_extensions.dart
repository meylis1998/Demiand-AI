import 'package:intl/intl.dart';

/// Extension methods on DateTime
extension DateTimeExtensions on DateTime {
  /// Formats the date as 'yyyy-MM-dd'
  String get toDateString => DateFormat('yyyy-MM-dd').format(this);

  /// Formats the time as 'HH:mm'
  String get toTimeString => DateFormat('HH:mm').format(this);

  /// Formats the date and time as 'yyyy-MM-dd HH:mm'
  String get toDateTimeString => DateFormat('yyyy-MM-dd HH:mm').format(this);

  /// Formats the date as 'MMM d, yyyy' (e.g., 'Jan 1, 2024')
  String get toReadableDate => DateFormat('MMM d, yyyy').format(this);

  /// Formats the date as 'MMMM d, yyyy' (e.g., 'January 1, 2024')
  String get toFullDate => DateFormat('MMMM d, yyyy').format(this);

  /// Formats the time as 'h:mm a' (e.g., '1:30 PM')
  String get toReadableTime => DateFormat('h:mm a').format(this);

  /// Formats the date with custom pattern
  String format(String pattern) => DateFormat(pattern).format(this);

  /// Returns true if this date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns true if this date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Returns true if this date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Returns true if this date is in the past
  bool get isPast => isBefore(DateTime.now());

  /// Returns true if this date is in the future
  bool get isFuture => isAfter(DateTime.now());

  /// Returns the start of the day (00:00:00)
  DateTime get startOfDay => DateTime(year, month, day);

  /// Returns the end of the day (23:59:59)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Returns the start of the week (Monday)
  DateTime get startOfWeek {
    final daysToSubtract = weekday - 1;
    return subtract(Duration(days: daysToSubtract)).startOfDay;
  }

  /// Returns the end of the week (Sunday)
  DateTime get endOfWeek {
    final daysToAdd = 7 - weekday;
    return add(Duration(days: daysToAdd)).endOfDay;
  }

  /// Returns the start of the month
  DateTime get startOfMonth => DateTime(year, month);

  /// Returns the end of the month
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59);

  /// Returns a human-readable relative time string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    }
  }

  /// Returns the age in years from this date
  int get age {
    final now = DateTime.now();
    var age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age;
  }

  /// Adds days to this date
  DateTime addDays(int days) => add(Duration(days: days));

  /// Subtracts days from this date
  DateTime subtractDays(int days) => subtract(Duration(days: days));

  /// Adds months to this date
  DateTime addMonths(int months) {
    var newMonth = month + months;
    var newYear = year;
    while (newMonth > 12) {
      newMonth -= 12;
      newYear++;
    }
    while (newMonth < 1) {
      newMonth += 12;
      newYear--;
    }
    final lastDayOfMonth = DateTime(newYear, newMonth + 1, 0).day;
    final newDay = day > lastDayOfMonth ? lastDayOfMonth : day;
    return DateTime(newYear, newMonth, newDay, hour, minute, second);
  }

  /// Returns true if this date is the same day as the other date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
