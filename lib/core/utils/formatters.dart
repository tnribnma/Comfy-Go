import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final DateFormat _shortDate = DateFormat('d MMM');
  static final DateFormat _fullDate = DateFormat('EEE, d MMM yyyy');
  static final DateFormat _weekday = DateFormat('EEE, d MMM');
  static final DateFormat _monthYear = DateFormat('MMM yyyy');

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String fullDate(DateTime date) => _fullDate.format(date);

  static String weekday(DateTime date) => _weekday.format(date);

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String dateRange(DateTime start, DateTime end) =>
      '${_shortDate.format(start)} – ${_shortDate.format(end)}';

  static String dateRangeWithYear(DateTime start, DateTime end) =>
      '${_shortDate.format(start)} – ${_shortDate.format(end)} ${end.year}';

  static String days(int count) => count == 1 ? '1 day' : '$count days';

  static String activities(int count) =>
      count == 1 ? '1 activity' : '$count activities';

  static String timeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  static String countdown(DateTime start) {
    final now = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(start);
    final difference = day.difference(now).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference > 1) return 'In $difference days';
    if (difference == -1) return '1 day ago';
    return '${difference.abs()} days ago';
  }

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static String money(double amount) => '\$${amount.toStringAsFixed(2)}';

  static final NumberFormat _taka = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'Tk ',
    decimalDigits: 0,
  );

  /// Bangladeshi taka, rounded to the nearest whole taka.
  static String taka(double amount) => _taka.format(amount);

  static String firstName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Traveler';
    return trimmed.split(RegExp(r'\s+')).first;
  }
}
