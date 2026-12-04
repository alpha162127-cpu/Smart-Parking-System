import 'package:flutter/material.dart';
import '../../core/utils/date_time_utils.dart';
import 'car_type.dart';

class BookingModel {
  final String bookingId;
  final String spotId;
  final String parkingName;
  final String parkingAddress;
  final DateTime date;
  final TimeOfDay arrivalTime;
  final int durationHours;
  final CarType carType;
  final String? vehicleNumber;
  final String slotNumber;
  final double totalCost;
  final String statusLabel;
  final bool isPrototype;

  BookingModel({
    required this.bookingId,
    this.spotId = '',
    required this.parkingName,
    required this.parkingAddress,
    required this.date,
    required this.arrivalTime,
    required this.durationHours,
    required this.carType,
    this.vehicleNumber,
    required this.slotNumber,
    required this.totalCost,
    this.statusLabel = 'Prototype Pass',
    this.isPrototype = true,
  });

  TimeOfDay get departureTime =>
      DateTimeUtils.addHours(arrivalTime, durationHours);

  bool get endsNextDay =>
      DateTimeUtils.crossesMidnight(arrivalTime, durationHours);

  String get formattedTimeRange =>
      DateTimeUtils.formatTimeRange(arrivalTime, durationHours);
}
