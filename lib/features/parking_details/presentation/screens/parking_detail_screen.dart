import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/availability_badge.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/models/car_type.dart';
import '../../../../shared/models/parking_spot.dart';
import '../../../../shared/widgets/duration_slider.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';

class ParkingDetailScreen extends ConsumerStatefulWidget {
  final ParkingSpot spot;
  final VoidCallback onBack;
  final ValueChanged<BookingModel> onConfirmBooking;

  const ParkingDetailScreen({
    super.key,
    required this.spot,
    required this.onBack,
    required this.onConfirmBooking,
  });

  @override
  ConsumerState<ParkingDetailScreen> createState() =>
      _ParkingDetailScreenState();
}

class _ParkingDetailScreenState extends ConsumerState<ParkingDetailScreen> {
  late DateTime _currentMonth;
  int _galleryIndex = 0;
  final PageController _galleryController = PageController();

  @override
  void initState() {
    super.initState();
    final initialDate = ref.read(bookingFlowProvider).selectedDate;
    _currentMonth = DateTime(initialDate.year, initialDate.month, 1);
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void _previousMonth() {
    final prev = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    final currentMonthStart = DateTime(_today.year, _today.month, 1);
    if (prev.isBefore(currentMonthStart)) return;
    setState(() => _currentMonth = prev);
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  int _daysInMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0).day;
  }

  double _hourlyRateFor(CarType carType) {
    return (widget.spot.ratePerHour * carType.priceMultiplier).roundToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingFlowProvider);
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.contains(widget.spot.id);

    final selectedDate = bookingState.selectedDate;
    final arrivalTime = bookingState.arrivalTime;
    final durationHours = bookingState.durationHours;
    final selectedCarType = widget.spot.supportsVehicle(
      bookingState.selectedCarType.id,
    )
        ? bookingState.selectedCarType
        : CarType.defaultCarTypes[1];

    final leavingTime = DateTimeUtils.addHours(arrivalTime, durationHours);
    final crossesMidnight = DateTimeUtils.crossesMidnight(
      arrivalTime,
      durationHours,
    );
    final hourlyRate = _hourlyRateFor(selectedCarType);
    final totalCost = durationHours * hourlyRate;

    final supportedVehicles = CarType.allTypes
        .where((type) => widget.spot.supportsVehicle(type.id))
        .toList();

    final totalDays = _daysInMonth(_currentMonth);
    final firstWeekday =
        DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;
    final leadingBlanks = firstWeekday - 1;
    final canGoPreviousMonth = _currentMonth.isAfter(
      DateTime(_today.year, _today.month, 1),
    );
    final isFull = widget.spot.availableSpots <= 0;

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: CustomAppBar(
        title: 'Parking details',
        onBack: widget.onBack,
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? AppColors.errorRed : AppColors.darkText,
            ),
            onPressed: () {
              ref
                  .read(favoritesProvider.notifier)
                  .toggleFavorite(widget.spot.id);
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Prototype Parking Image Gallery
                    _FacilityGallery(
                      spot: widget.spot,
                      controller: _galleryController,
                      currentIndex: _galleryIndex,
                      onPageChanged: (idx) {
                        setState(() => _galleryIndex = idx);
                      },
                    ),

                    const SizedBox(height: 18),

                    // 2. Parking Name, Availability & Pricing Summary
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.spot.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.darkText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: AppColors.primaryOrange,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      widget.spot.address,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.mutedText,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AvailabilityBadge(
                          availableSpots: widget.spot.availableSpots,
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Hourly, Daily (when available), Spaces, Distance & Opening Hours
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaInfoPill(
                          icon: Icons.payments_outlined,
                          label:
                              '${CurrencyFormatter.formatHourly(widget.spot.ratePerHour)} base',
                          highlight: true,
                        ),
                        if (widget.spot.dailyRate != null)
                          _MetaInfoPill(
                            icon: Icons.calendar_view_day_rounded,
                            label:
                                '${CurrencyFormatter.formatWhole(widget.spot.dailyRate!)}/day',
                          ),
                        if (widget.spot.totalSpaces != null)
                          _MetaInfoPill(
                            icon: Icons.local_parking_rounded,
                            label:
                                '${widget.spot.availableSpots}/${widget.spot.totalSpaces} free',
                          ),
                        if (widget.spot.distanceKm != null)
                          _MetaInfoPill(
                            icon: Icons.directions_walk_rounded,
                            label:
                                '${widget.spot.distanceKm!.toStringAsFixed(1)} km • ${widget.spot.walkTime}',
                          )
                        else
                          _MetaInfoPill(
                            icon: Icons.directions_walk_rounded,
                            label: widget.spot.walkTime,
                          ),
                        if (widget.spot.openingHours != null)
                          _MetaInfoPill(
                            icon: Icons.schedule_rounded,
                            label: widget.spot.openingHours!,
                          ),
                      ],
                    ),

                    // Description (if present in model)
                    if (widget.spot.description != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        widget.spot.description!,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.bodyText,
                        ),
                      ),
                    ],

                    // Facilities (if present in model)
                    if (widget.spot.facilities.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const SectionHeader(title: 'Parking Facilities'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.spot.facilities.map((facility) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.borderGrey),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 14,
                                  color: AppColors.primaryOrange,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  facility,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkText,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 20),

                    // Calendar Date Selection
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_monthName(_currentMonth.month)} ${_currentMonth.year}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed:
                                  canGoPreviousMonth ? _previousMonth : null,
                              icon: Icon(
                                Icons.chevron_left_rounded,
                                color: canGoPreviousMonth
                                    ? AppColors.darkText
                                    : AppColors.borderGrey,
                              ),
                            ),
                            IconButton(
                              onPressed: _nextMonth,
                              icon: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']
                          .map((day) {
                        return Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: leadingBlanks + totalDays,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 6,
                        childAspectRatio: 1.0,
                      ),
                      itemBuilder: (context, index) {
                        if (index < leadingBlanks) {
                          return const SizedBox.shrink();
                        }
                        final dayNumber = index - leadingBlanks + 1;
                        final cellDate = DateTime(
                          _currentMonth.year,
                          _currentMonth.month,
                          dayNumber,
                        );
                        final isPast = cellDate.isBefore(_today);
                        final isSelected = cellDate.year == selectedDate.year &&
                            cellDate.month == selectedDate.month &&
                            cellDate.day == selectedDate.day;

                        return GestureDetector(
                          onTap: isPast
                              ? null
                              : () {
                                  ref
                                      .read(bookingFlowProvider.notifier)
                                      .updateDate(cellDate);
                                },
                          child: Center(
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryOrange
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primaryOrange
                                              .withOpacity(0.35),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : (isPast
                                          ? AppColors.borderGrey
                                          : AppColors.darkText),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Car Type & Size Section
                    const SectionHeader(
                      title: 'Vehicle Type & Size',
                      badgeText: 'Price varies by size',
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: supportedVehicles.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final type = supportedVehicles[index];
                          final isSelected = type.id == selectedCarType.id;
                          final pricePerHour = _hourlyRateFor(type);

                          return GestureDetector(
                            onTap: () {
                              ref
                                  .read(bookingFlowProvider.notifier)
                                  .updateCarType(type);
                            },
                            child: AnimatedContainer(
                              width: 146,
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryOrangeTint
                                    : const Color(0xFFFBFBFD),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryOrange
                                      : AppColors.borderGrey,
                                  width: isSelected ? 1.8 : 1.0,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primaryOrange
                                              .withOpacity(0.12),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Icon(
                                        type.icon,
                                        size: 22,
                                        color: isSelected
                                            ? AppColors.primaryOrange
                                            : AppColors.mutedText,
                                      ),
                                      if (isSelected)
                                        Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primaryOrange,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check,
                                            size: 11,
                                            color: Colors.white,
                                          ),
                                        ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        type.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w700,
                                          color: isSelected
                                              ? AppColors.primaryOrange
                                              : AppColors.darkText,
                                        ),
                                      ),
                                      Text(
                                        type.sizeSubtitle,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey.shade500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    CurrencyFormatter.formatHourly(
                                      pricePerHour,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? AppColors.darkText
                                          : AppColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Parking Duration Slider (minimum 1 hr)
                    DurationSliderWidget(
                      value: durationHours,
                      min: 1,
                      max: 12,
                      onChanged: (val) {
                        ref
                            .read(bookingFlowProvider.notifier)
                            .updateDuration(val);
                      },
                    ),

                    const SizedBox(height: 24),

                    // Arriving -> Leaving Time Row
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: arrivalTime,
                              );
                              if (picked != null) {
                                ref
                                    .read(bookingFlowProvider.notifier)
                                    .updateArrivalTime(picked);
                              }
                            },
                            child: _TimeSummaryCard(
                              label: 'ARRIVING',
                              timeText:
                                  DateTimeUtils.formatTimeOfDay(arrivalTime),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.secondaryText,
                            size: 20,
                          ),
                        ),
                        Expanded(
                          child: _TimeSummaryCard(
                            label: crossesMidnight ? 'LEAVING (+1D)' : 'LEAVING',
                            timeText:
                                DateTimeUtils.formatTimeOfDay(leavingTime),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Estimated Cost Breakdown
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.subtleBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Estimated total',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${CurrencyFormatter.formatHourly(hourlyRate)} (${selectedCarType.name}) × $durationHours hr${durationHours == 1 ? '' : 's'}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatWhole(totalCost),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.darkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Book Now CTA
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: PrimaryButton(
                label: isFull
                    ? 'Currently Full'
                    : 'Book Now • ${CurrencyFormatter.formatWhole(totalCost)}',
                onPressed: isFull
                    ? null
                    : () {
                        final demoRef =
                            'SPS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                        final booking = BookingModel(
                          bookingId: demoRef,
                          spotId: widget.spot.id,
                          parkingName: widget.spot.name,
                          parkingAddress: widget.spot.address,
                          date: selectedDate,
                          arrivalTime: arrivalTime,
                          durationHours: durationHours,
                          carType: selectedCarType,
                          vehicleNumber: 'Demo Vehicle',
                          slotNumber:
                              'A05 1st Floor (${selectedCarType.name} Bay)',
                          totalCost: totalCost,
                          statusLabel: 'Prototype Pass',
                          isPrototype: true,
                        );
                        widget.onConfirmBooking(booking);
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FacilityGallery extends StatelessWidget {
  final ParkingSpot spot;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  const _FacilityGallery({
    required this.spot,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final slides = [
      (
        title: 'Entry & Access',
        subtitle: spot.openingHours ?? 'Standard Operating Hours',
        icon: Icons.local_parking_rounded,
        colors: const [Color(0xFF1E2022), Color(0xFF374151)],
      ),
      (
        title: 'Capacity Overview',
        subtitle: spot.totalSpaces != null
            ? '${spot.availableSpots} of ${spot.totalSpaces} bays available'
            : '${spot.availableSpots} sample bays available',
        icon: Icons.directions_car_filled_rounded,
        colors: const [Color(0xFFFA5A2A), Color(0xFFE04415)],
      ),
      (
        title: 'Facility Features',
        subtitle: spot.facilities.isNotEmpty
            ? spot.facilities.take(2).join(' • ')
            : 'Prototype parking facility preview',
        icon: Icons.verified_user_outlined,
        colors: const [Color(0xFF334155), Color(0xFF1E293B)],
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 168,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: Stack(
              children: [
                PageView.builder(
                  controller: controller,
                  itemCount: slides.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, index) {
                    final slide = slides[index];
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: slide.colors,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  slide.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  slide.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white.withOpacity(0.88),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              slide.icon,
                              size: 34,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.42),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Prototype Preview',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  right: 14,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(slides.length, (idx) {
                      final active = idx == currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(left: 5),
                        width: active ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? Colors.white
                              : Colors.white.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetaInfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;

  const _MetaInfoPill({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primaryOrangeSurface
            : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight
              ? AppColors.primaryOrange.withOpacity(0.3)
              : AppColors.borderGrey,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: highlight ? AppColors.primaryOrange : AppColors.mutedText,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primaryOrange : AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeSummaryCard extends StatelessWidget {
  final String label;
  final String timeText;

  const _TimeSummaryCard({
    required this.label,
    required this.timeText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.secondaryText,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  timeText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
              ),
              const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: AppColors.primaryOrange,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
