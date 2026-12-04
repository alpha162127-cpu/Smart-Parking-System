import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/data/sample_parking_data.dart';

/// Tracks favorite parking spot IDs across Explore and Search screens.
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier()
      : super(
          SampleParkingData.spots
              .where((spot) => spot.isFavorite)
              .map((spot) => spot.id)
              .toSet(),
        );

  void toggleFavorite(String spotId) {
    if (state.contains(spotId)) {
      state = {...state}..remove(spotId);
    } else {
      state = {...state, spotId};
    }
  }

  bool isFavorite(String spotId) => state.contains(spotId);
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier();
});
