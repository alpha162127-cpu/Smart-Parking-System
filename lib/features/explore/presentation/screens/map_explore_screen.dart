import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/parking_card.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../shared/models/car_type.dart';
import '../../../../shared/models/parking_spot.dart';
import '../../../../shared/widgets/duration_slider.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../providers/explore_provider.dart';
import '../widgets/custom_map_view.dart';

class MapExploreScreen extends ConsumerStatefulWidget {
  final ValueChanged<ParkingSpot> onBookNow;
  final VoidCallback onSearchTap;

  const MapExploreScreen({
    super.key,
    required this.onBookNow,
    required this.onSearchTap,
  });

  @override
  ConsumerState<MapExploreScreen> createState() => _MapExploreScreenState();
}

class _MapExploreScreenState extends ConsumerState<MapExploreScreen> {
  late PageController _pageController;
  final TransformationController _mapTransformController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.88);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _mapTransformController.dispose();
    super.dispose();
  }

  void _selectSpotFromMarker(List<ParkingSpot> lots, ParkingSpot spot) {
    final idx = lots.indexWhere((element) => element.id == spot.id);
    if (idx < 0) return;
    ref.read(exploreCarouselIndexProvider.notifier).state = idx;
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        idx,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openDurationSelector() {
    CustomBottomSheet.show<void>(
      context: context,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, sheetRef, _) {
            final bookingState = sheetRef.watch(bookingFlowProvider);
            final duration = bookingState.durationHours;
            final arrival = bookingState.arrivalTime;

            return CustomBottomSheet(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Select Booking Window',
                    badgeText: 'Syncs with Details',
                  ),
                  const SizedBox(height: 16),
                  DurationSliderWidget(
                    value: duration,
                    min: 1,
                    max: 12,
                    onChanged: (val) {
                      sheetRef
                          .read(bookingFlowProvider.notifier)
                          .updateDuration(val);
                    },
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [1, 2, 3, 4, 6, 8].map((hrs) {
                      final isSelected = hrs == duration;
                      return ChoiceChip(
                        label: Text('$hrs hr${hrs == 1 ? '' : 's'}'),
                        selected: isSelected,
                        selectedColor: AppColors.primaryOrangeSurface,
                        labelStyle: TextStyle(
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
                              .read(bookingFlowProvider.notifier)
                              .updateDuration(hrs);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: arrival,
                      );
                      if (picked != null) {
                        sheetRef
                            .read(bookingFlowProvider.notifier)
                            .updateArrivalTime(picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.borderGrey),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            color: AppColors.primaryOrange,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Arrival: ${DateTimeUtils.formatTimeRange(arrival, duration)}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                          const Text(
                            'Change',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Apply Duration',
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

  void _openMapFilters() {
    CustomBottomSheet.show<void>(
      context: context,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, sheetRef, _) {
            final availableOnly = sheetRef.watch(exploreAvailableOnlyProvider);
            final maxRate = sheetRef.watch(exploreMaxRateProvider);
            final isCar = sheetRef.watch(mapVehicleIsCarProvider);

            return CustomBottomSheet(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Map Filters',
                    trailing: TextButton(
                      onPressed: () {
                        sheetRef
                            .read(exploreAvailableOnlyProvider.notifier)
                            .state = false;
                        sheetRef.read(exploreMaxRateProvider.notifier).state =
                            null;
                        sheetRef.read(mapVehicleIsCarProvider.notifier).state =
                            true;
                        sheetRef
                            .read(exploreCarouselIndexProvider.notifier)
                            .state = 0;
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
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryOrange,
                    title: const Text(
                      'Only show lots with open spots',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    value: availableOnly,
                    onChanged: (val) {
                      sheetRef
                          .read(exploreAvailableOnlyProvider.notifier)
                          .state = val;
                      sheetRef
                          .read(exploreCarouselIndexProvider.notifier)
                          .state = 0;
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Maximum hourly rate',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [null, 50.0, 60.0, 70.0].map((rate) {
                      final isSelected = maxRate == rate;
                      final label = rate == null
                          ? 'Any price'
                          : 'Up to ${CurrencyFormatter.formatHourly(rate)}';
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: AppColors.primaryOrangeSurface,
                        labelStyle: TextStyle(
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
                          sheetRef.read(exploreMaxRateProvider.notifier).state =
                              rate;
                          sheetRef
                              .read(exploreCarouselIndexProvider.notifier)
                              .state = 0;
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Active mode: ${isCar ? 'Car' : 'Two-Wheeler'}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: 'Show Results',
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
    final parkingLots = ref.watch(exploreFilteredSpotsProvider);
    final favorites = ref.watch(favoritesProvider);
    final rawPage = ref.watch(exploreCarouselIndexProvider);
    final currentPage =
        parkingLots.isEmpty ? 0 : rawPage.clamp(0, parkingLots.length - 1);
    final selectedSpot =
        parkingLots.isEmpty ? null : parkingLots[currentPage];
    final isCarSelected = ref.watch(mapVehicleIsCarProvider);
    final bookingState = ref.watch(bookingFlowProvider);
    final hasActiveFilters = ref.watch(exploreAvailableOnlyProvider) ||
        ref.watch(exploreMaxRateProvider) != null;

    final dateLabel = DateTimeUtils.formatShortDateLabel(
      bookingState.selectedDate,
    );
    final timeRange = DateTimeUtils.formatTimeRange(
      bookingState.arrivalTime,
      bookingState.durationHours,
    );

    return Stack(
      children: [
        // Simulated Vector Map Prototype
        Positioned.fill(
          child: CustomMapView(
            spots: parkingLots,
            selectedSpot: selectedSpot,
            isCarSelected: isCarSelected,
            transformationController: _mapTransformController,
            onSpotSelected: (spot) => _selectSpotFromMarker(parkingLots, spot),
          ),
        ),

        // Top Booking Bar + Simulated Map Prototype Label
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: widget.onSearchTap,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'BOOKING FOR',
                                    style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.search_rounded,
                                    size: 13,
                                    color: AppColors.primaryOrange,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '$dateLabel $timeRange',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Functional Duration Selector Pill
                    InkWell(
                      onTap: _openDurationSelector,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrangeSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primaryOrange.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${bookingState.durationHours} hr${bookingState.durationHours == 1 ? '' : 's'}',
                              style: const TextStyle(
                                color: AppColors.primaryOrange,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.primaryOrange,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Functional Filter Icon Button
                    InkWell(
                      onTap: _openMapFilters,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: hasActiveFilters
                              ? AppColors.primaryOrangeSurface
                              : const Color(0xFFF4F5F8),
                          borderRadius: BorderRadius.circular(10),
                          border: hasActiveFilters
                              ? Border.all(
                                  color: AppColors.primaryOrange.withOpacity(0.4),
                                )
                              : null,
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          color: hasActiveFilters
                              ? AppColors.primaryOrange
                              : AppColors.bodyText,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Subtle prototype disclosure & nearby count badge
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderGrey),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.layers_outlined,
                            size: 13,
                            color: AppColors.mutedText,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Simulated Map Prototype',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderGrey),
                      ),
                      child: Text(
                        '${parkingLots.length} sample lot${parkingLots.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Bottom Responsive Controls + Parking Preview Carousel
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Responsive Map Controls Row (Vehicle selector + GPS Locate button)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Improved Vehicle Type Switcher (Car / Two-Wheeler)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderGrey),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _VehicleModeChip(
                            icon: Icons.directions_car_filled_rounded,
                            label: 'Car',
                            isSelected: isCarSelected,
                            onTap: () {
                              ref.read(mapVehicleIsCarProvider.notifier).state =
                                  true;
                              if (bookingState.selectedCarType.isTwoWheeler) {
                                ref
                                    .read(bookingFlowProvider.notifier)
                                    .updateCarType(CarType.defaultCarTypes[1]);
                              }
                            },
                          ),
                          _VehicleModeChip(
                            icon: Icons.two_wheeler_rounded,
                            label: 'Bike',
                            isSelected: !isCarSelected,
                            onTap: () {
                              ref.read(mapVehicleIsCarProvider.notifier).state =
                                  false;
                              ref
                                  .read(bookingFlowProvider.notifier)
                                  .updateCarType(CarType.twoWheeler);
                            },
                          ),
                        ],
                      ),
                    ),

                    // Location Button
                    Material(
                      color: AppColors.cardBg,
                      shape: const CircleBorder(),
                      elevation: 4,
                      shadowColor: Colors.black.withOpacity(0.14),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          _mapTransformController.value = Matrix4.identity();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Centered on simulated vehicle location',
                              ),
                              duration: Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: const SizedBox(
                          width: 46,
                          height: 46,
                          child: Icon(
                            Icons.my_location_rounded,
                            color: AppColors.primaryOrange,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Bottom Carousel or Empty Filter Fallback
              if (parkingLots.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: AppRadius.card,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: EmptyStateWidget(
                      icon: Icons.filter_alt_off_rounded,
                      title: 'No matching sample lots',
                      subtitle:
                          'Try clearing the map filters or switching vehicle mode.',
                      actionLabel: 'Reset Filters',
                      onAction: () {
                        ref.read(exploreAvailableOnlyProvider.notifier).state =
                            false;
                        ref.read(exploreMaxRateProvider.notifier).state = null;
                        ref.read(mapVehicleIsCarProvider.notifier).state = true;
                      },
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 204,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: parkingLots.length,
                    onPageChanged: (idx) {
                      ref.read(exploreCarouselIndexProvider.notifier).state =
                          idx;
                    },
                    itemBuilder: (context, index) {
                      final lot = parkingLots[index];
                      final isFav = favorites.contains(lot.id);

                      return AnimatedPadding(
                        duration: const Duration(milliseconds: 250),
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: currentPage == index ? 0 : 6,
                        ),
                        child: ParkingCard(
                          spot: lot,
                          isFavorite: isFav,
                          showAvailabilityBadge: true,
                          onFavoriteTap: () {
                            ref
                                .read(favoritesProvider.notifier)
                                .toggleFavorite(lot.id);
                          },
                          onTap: () => widget.onBookNow(lot),
                          onBookNow: () => widget.onBookNow(lot),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VehicleModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _VehicleModeChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.mutedText,
              size: 18,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
