import 'package:flutter/material.dart';
import 'car_type.dart';

class BookingModel {
  final String bookingId;
  final String parkingName;
  final String parkingAddress;
  final DateTime date;
  final TimeOfDay arrivalTime;
  final int durationHours;
  final CarType carType;
  final String vehicleNumber;
  final String slotNumber;
  final double totalCost;

  BookingModel({
    required this.bookingId,
    required this.parkingName,
    required this.parkingAddress,
    required this.date,
    required this.arrivalTime,
    required this.durationHours,
    required this.carType,
    required this.vehicleNumber,
    required this.slotNumber,
    required this.totalCost,
  });

  TimeOfDay get departureTime {
    int totalMinutes = arrivalTime.hour * 60 + arrivalTime.minute + (durationHours * 60);
    int newHour = (totalMinutes ~/ 60) % 24;
    int newMinute = totalMinutes % 60;
    return TimeOfDay(hour: newHour, minute: newMinute);
  }

  String get formattedTimeRange {
    String formatTime(TimeOfDay t) {
      final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
      final minute = t.minute.toString().padLeft(2, '0');
      final period = t.period == DayPeriod.am ? 'AM' : 'PM';
      return '${hour.toString().padLeft(2, '0')}:$minute $period';
    }

    return '${formatTime(arrivalTime)} - ${formatTime(departureTime)}';
  }
}
