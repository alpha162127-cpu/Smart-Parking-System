import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/parking_spot.dart';
import '../../../explore/presentation/providers/explore_provider.dart';

enum SearchSortOption {
  recommended('Recommended'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  distanceNearest('Nearest');

  final String label;
  const SearchSortOption(this.label);
}

class SearchFilterState {
  final double minPrice;
  final double maxPrice;
  final bool availableOnly;
  final SearchSortOption sortBy;

  const SearchFilterState({
    this.minPrice = 0,
    this.maxPrice = 100,
    this.availableOnly = false,
    this.sortBy = SearchSortOption.recommended,
  });

  bool get hasActiveFilters =>
      minPrice > 0 ||
      maxPrice < 100 ||
      availableOnly ||
      sortBy != SearchSortOption.recommended;

  SearchFilterState copyWith({
    double? minPrice,
    double? maxPrice,
    bool? availableOnly,
    SearchSortOption? sortBy,
  }) {
    return SearchFilterState(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      availableOnly: availableOnly ?? this.availableOnly,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class SearchFilterNotifier extends StateNotifier<SearchFilterState> {
  SearchFilterNotifier() : super(const SearchFilterState());

  void setPriceRange(double min, double max) {
    state = state.copyWith(minPrice: min, maxPrice: max);
  }

  void setAvailableOnly(bool value) {
    state = state.copyWith(availableOnly: value);
  }

  void setSortOption(SearchSortOption option) {
    state = state.copyWith(sortBy: option);
  }

  void reset() {
    state = const SearchFilterState();
  }
}

class RecentSearchesNotifier extends StateNotifier<List<String>> {
  RecentSearchesNotifier()
      : super(const ['DLF Cyber', 'Mall of India']);

  void addSearch(String term) {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;
    final updated = [
      trimmed,
      ...state.where((e) => e.toLowerCase() != trimmed.toLowerCase()),
    ];
    state = updated.take(5).toList();
  }

  void removeSearch(String term) {
    state = state.where((e) => e != term).toList();
  }

  void clearAll() {
    state = const [];
  }
}

/// Current search query in SearchScreen.
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchFilterProvider =
    StateNotifierProvider<SearchFilterNotifier, SearchFilterState>((ref) {
  return SearchFilterNotifier();
});

final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>((ref) {
  return RecentSearchesNotifier();
});

/// Filtered & sorted parking spots derived reactively from query & filters.
final filteredParkingSpotsProvider = Provider<List<ParkingSpot>>((ref) {
  final spots = ref.watch(parkingSpotsCatalogProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final filter = ref.watch(searchFilterProvider);

  final filtered = spots.where((spot) {
    final matchesQuery = query.isEmpty ||
        spot.name.toLowerCase().contains(query) ||
        spot.address.toLowerCase().contains(query);

    final matchesPrice =
        spot.ratePerHour >= filter.minPrice &&
        spot.ratePerHour <= filter.maxPrice;

    final matchesAvailability = !filter.availableOnly || spot.availableSpots > 0;

    return matchesQuery && matchesPrice && matchesAvailability;
  }).toList();

  switch (filter.sortBy) {
    case SearchSortOption.recommended:
      break;
    case SearchSortOption.priceLowToHigh:
      filtered.sort((a, b) => a.ratePerHour.compareTo(b.ratePerHour));
      break;
    case SearchSortOption.priceHighToLow:
      filtered.sort((a, b) => b.ratePerHour.compareTo(a.ratePerHour));
      break;
    case SearchSortOption.distanceNearest:
      filtered.sort(
        (a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999),
      );
      break;
  }

  return filtered;
});
