import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/parking_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../shared/models/parking_spot.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final VoidCallback onBack;
  final ValueChanged<ParkingSpot> onSelectSpot;

  const SearchScreen({
    super.key,
    required this.onBack,
    required this.onSelectSpot,
  });

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(searchQueryProvider);
    _controller = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    ref.read(searchQueryProvider.notifier).state = query;
  }

  void _handleSelectSpot(ParkingSpot spot) {
    final currentQuery = _controller.text.trim();
    if (currentQuery.isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).addSearch(currentQuery);
    }
    widget.onSelectSpot(spot);
  }

  void _openFilterSheet() {
    CustomBottomSheet.show<void>(
      context: context,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, sheetRef, _) {
            final filter = sheetRef.watch(searchFilterProvider);

            return CustomBottomSheet(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Filter & Sort',
                    trailing: TextButton(
                      onPressed: () {
                        sheetRef.read(searchFilterProvider.notifier).reset();
                      },
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          color: AppColors.primaryOrange,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Hourly Price Range',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                      ),
                      Text(
                        '${CurrencyFormatter.formatWhole(filter.minPrice)} - ${CurrencyFormatter.formatWhole(filter.maxPrice)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: RangeValues(filter.minPrice, filter.maxPrice),
                    min: 0,
                    max: 100,
                    divisions: 10,
                    activeColor: AppColors.primaryOrange,
                    inactiveColor: AppColors.lightGrey,
                    labels: RangeLabels(
                      CurrencyFormatter.formatWhole(filter.minPrice),
                      CurrencyFormatter.formatWhole(filter.maxPrice),
                    ),
                    onChanged: (values) {
                      sheetRef
                          .read(searchFilterProvider.notifier)
                          .setPriceRange(values.start, values.end);
                    },
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryOrange,
                    title: const Text(
                      'Available spaces only',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    value: filter.availableOnly,
                    onChanged: (val) {
                      sheetRef
                          .read(searchFilterProvider.notifier)
                          .setAvailableOnly(val);
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Sort By',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: SearchSortOption.values.map((option) {
                      final isSelected = filter.sortBy == option;
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: isSelected,
                        selectedColor: AppColors.primaryOrangeSurface,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppColors.primaryOrange
                              : AppColors.bodyText,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primaryOrange
                              : AppColors.borderGrey,
                        ),
                        onSelected: (_) {
                          sheetRef
                              .read(searchFilterProvider.notifier)
                              .setSortOption(option);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Apply Filters',
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSpots = ref.watch(filteredParkingSpotsProvider);
    final filter = ref.watch(searchFilterProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modern Search Input Row + Filter Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _controller,
                      hintText: 'Search by name or location...',
                      autofocus: false,
                      showClearButton: true,
                      prefixIcon: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.darkText,
                        ),
                        onPressed: widget.onBack,
                      ),
                      onChanged: (value) {
                        ref.read(searchQueryProvider.notifier).state = value;
                      },
                      onClear: () {
                        ref.read(searchQueryProvider.notifier).state = '';
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: _openFilterSheet,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: filter.hasActiveFilters
                            ? AppColors.primaryOrangeSurface
                            : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(
                          color: filter.hasActiveFilters
                              ? AppColors.primaryOrange
                              : AppColors.borderGrey,
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: filter.hasActiveFilters
                            ? AppColors.primaryOrange
                            : AppColors.darkText,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Quick Sort & Availability Chips
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  FilterChip(
                    label: const Text('Available Only'),
                    selected: filter.availableOnly,
                    selectedColor: AppColors.primaryOrangeSurface,
                    checkmarkColor: AppColors.primaryOrange,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: filter.availableOnly
                          ? AppColors.primaryOrange
                          : AppColors.bodyText,
                    ),
                    side: BorderSide(
                      color: filter.availableOnly
                          ? AppColors.primaryOrange
                          : AppColors.borderGrey,
                    ),
                    onSelected: (val) {
                      ref
                          .read(searchFilterProvider.notifier)
                          .setAvailableOnly(val);
                    },
                  ),
                  const SizedBox(width: 8),
                  ...SearchSortOption.values.map((option) {
                    final isSelected = filter.sortBy == option;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(option.label),
                        selected: isSelected,
                        selectedColor: AppColors.primaryOrangeSurface,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppColors.primaryOrange
                              : AppColors.bodyText,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primaryOrange
                              : AppColors.borderGrey,
                        ),
                        onSelected: (_) {
                          ref
                              .read(searchFilterProvider.notifier)
                              .setSortOption(option);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Recent Searches (Local Prototype State)
            if (recentSearches.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'RECENT SEARCHES (LOCAL)',
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 0.7,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        ref.read(recentSearchesProvider.notifier).clearAll();
                      },
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: recentSearches.map((term) {
                    return InputChip(
                      avatar: const Icon(
                        Icons.history_rounded,
                        size: 16,
                        color: AppColors.mutedText,
                      ),
                      label: Text(
                        term,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                      backgroundColor: AppColors.surfaceSubtle,
                      side: const BorderSide(color: AppColors.borderGrey),
                      onPressed: () => _applyQuery(term),
                      onDeleted: () {
                        ref
                            .read(recentSearchesProvider.notifier)
                            .removeSearch(term);
                      },
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
            ],

            const Divider(color: AppColors.lightGrey, thickness: 1, height: 1),

            // Results Count Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${filteredSpots.length} parking spot${filteredSpots.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedText,
                    ),
                  ),
                  if (filter.hasActiveFilters)
                    GestureDetector(
                      onTap: () {
                        ref.read(searchFilterProvider.notifier).reset();
                      },
                      child: const Text(
                        'Reset filters',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Search Results as ParkingCard list
            Expanded(
              child: filteredSpots.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.search_off_rounded,
                      title: 'No parking spots found',
                      subtitle:
                          'Try clearing filters or searching another area or facility name.',
                      actionLabel: 'Reset Filters',
                      onAction: () {
                        _applyQuery('');
                        ref.read(searchFilterProvider.notifier).reset();
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      itemCount: filteredSpots.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final spot = filteredSpots[index];
                        final isFav = favorites.contains(spot.id);
                        return ParkingCard(
                          spot: spot,
                          isFavorite: isFav,
                          showAvailabilityBadge: true,
                          onFavoriteTap: () {
                            ref
                                .read(favoritesProvider.notifier)
                                .toggleFavorite(spot.id);
                          },
                          onTap: () => _handleSelectSpot(spot),
                          onBookNow: () => _handleSelectSpot(spot),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
