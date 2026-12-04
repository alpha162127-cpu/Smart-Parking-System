import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/data/sample_parking_data.dart';
import '../../../../shared/models/parking_spot.dart';

/// Local catalog of parking spots (preserves existing prototype data).
final parkingSpotsCatalogProvider = Provider<List<ParkingSpot>>((ref) {
  return SampleParkingData.spots;
});

/// Map explore vehicle toggle state (true = car, false = two-wheeler).
final mapVehicleIsCarProvider = StateProvider<bool>((ref) => true);

/// Map explore filter: show only facilities with available spots.
final exploreAvailableOnlyProvider = StateProvider<bool>((ref) => false);

/// Map explore filter: optional maximum hourly rate.
final exploreMaxRateProvider = StateProvider<double?>((ref) => null);

/// Filtered parking spots displayed on MapExploreScreen markers & carousel.
final exploreFilteredSpotsProvider = Provider<List<ParkingSpot>>((ref) {
  final allSpots = ref.watch(parkingSpotsCatalogProvider);
  final isCarSelected = ref.watch(mapVehicleIsCarProvider);
  final availableOnly = ref.watch(exploreAvailableOnlyProvider);
  final maxRate = ref.watch(exploreMaxRateProvider);

  return allSpots.where((spot) {
    if (availableOnly && spot.availableSpots <= 0) {
      return false;
    }
    if (!isCarSelected && !spot.supportsVehicle('two_wheeler')) {
      return false;
    }
    if (maxRate != null && spot.ratePerHour > maxRate) {
      return false;
    }
    return true;
  }).toList();
});

/// Currently highlighted carousel page index on MapExploreScreen.
final exploreCarouselIndexProvider = StateProvider<int>((ref) => 0);
