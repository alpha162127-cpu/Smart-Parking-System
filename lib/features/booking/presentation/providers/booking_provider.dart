import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/data/sample_parking_data.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/car_type.dart';
import '../../../../shared/models/parking_spot.dart';

class BookingFlowState {
  final ParkingSpot selectedSpot;
  final BookingModel? currentBooking;
  final DateTime selectedDate;
  final TimeOfDay arrivalTime;
  final int durationHours;
  final CarType selectedCarType;

  const BookingFlowState({
    required this.selectedSpot,
    this.currentBooking,
    required this.selectedDate,
    required this.arrivalTime,
    required this.durationHours,
    required this.selectedCarType,
  });

  BookingFlowState copyWith({
    ParkingSpot? selectedSpot,
    BookingModel? currentBooking,
    bool clearCurrentBooking = false,
    DateTime? selectedDate,
    TimeOfDay? arrivalTime,
    int? durationHours,
    CarType? selectedCarType,
  }) {
    return BookingFlowState(
      selectedSpot: selectedSpot ?? this.selectedSpot,
      currentBooking:
          clearCurrentBooking ? null : (currentBooking ?? this.currentBooking),
      selectedDate: selectedDate ?? this.selectedDate,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      durationHours: durationHours ?? this.durationHours,
      selectedCarType: selectedCarType ?? this.selectedCarType,
    );
  }
}

class BookingFlowNotifier extends StateNotifier<BookingFlowState> {
  BookingFlowNotifier()
      : super(
          BookingFlowState(
            selectedSpot: SampleParkingData.spots.first,
            currentBooking: null,
            selectedDate: _todayDate(),
            arrivalTime: const TimeOfDay(hour: 9, minute: 30),
            durationHours: 2,
            selectedCarType: CarType.defaultCarTypes[1],
          ),
        );

  static DateTime _todayDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void selectSpot(ParkingSpot spot) {
    final compatibleCarType = spot.supportsVehicle(state.selectedCarType.id)
        ? state.selectedCarType
        : CarType.defaultCarTypes[1];
    state = state.copyWith(
      selectedSpot: spot,
      selectedCarType: compatibleCarType,
    );
  }

  void updateDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void updateArrivalTime(TimeOfDay time) {
    state = state.copyWith(arrivalTime: time);
  }

  void updateDuration(int hours) {
    final clamped = hours.clamp(1, 12);
    state = state.copyWith(durationHours: clamped);
  }

  void updateCarType(CarType carType) {
    state = state.copyWith(selectedCarType: carType);
  }

  void setConfirmedBooking(BookingModel booking) {
    state = state.copyWith(currentBooking: booking);
  }

  void clearBooking() {
    state = state.copyWith(clearCurrentBooking: true);
  }
}

final bookingFlowProvider =
    StateNotifierProvider<BookingFlowNotifier, BookingFlowState>((ref) {
  return BookingFlowNotifier();
});
