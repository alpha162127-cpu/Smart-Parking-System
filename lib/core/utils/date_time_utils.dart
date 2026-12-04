import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Shared date and time formatting utilities.
class DateTimeUtils {
  const DateTimeUtils._();

  static String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  static TimeOfDay addHours(TimeOfDay start, int durationHours) {
    final totalMinutes = start.hour * 60 + start.minute + (durationHours * 60);
    final newHour = (totalMinutes ~/ 60) % 24;
    final newMinute = totalMinutes % 60;
    return TimeOfDay(hour: newHour, minute: newMinute);
  }

  static bool crossesMidnight(TimeOfDay start, int durationHours) {
    final totalMinutes = start.hour * 60 + start.minute + (durationHours * 60);
    return totalMinutes >= 24 * 60;
  }

  static String formatTimeRange(TimeOfDay start, int durationHours) {
    final end = addHours(start, durationHours);
    final nextDaySuffix = crossesMidnight(start, durationHours) ? ' (+1d)' : '';
    return '${formatTimeOfDay(start)} - ${formatTimeOfDay(end)}$nextDaySuffix';
  }

  static String formatBookingDate(DateTime date) {
    return DateFormat('EEE, d MMM yyyy').format(date);
  }

  static String formatShortDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return 'Today';
    if (target == today.add(const Duration(days: 1))) return 'Tomorrow';
    return DateFormat('EEE, d MMM').format(date);
  }
}
