import 'package:flutter/material.dart';
import '../../shared/models/parking_spot.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../utils/currency_formatter.dart';
import 'availability_badge.dart';
import 'primary_button.dart';

class ParkingCard extends StatelessWidget {
  final ParkingSpot spot;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBookNow;
  final VoidCallback? onTap;
  final bool showAvailabilityBadge;

  const ParkingCard({
    super.key,
    required this.spot,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onBookNow,
    this.onTap,
    this.showAvailabilityBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final isFull = spot.availableSpots <= 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? onBookNow,
        borderRadius: AppRadius.card,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.subtleBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title & Favorite button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          spot.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          spot.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    child: InkWell(
                      onTap: onFavoriteTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite
                              ? AppColors.errorRed
                              : AppColors.iconMuted,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Walk time, distance & spots count
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.directions_walk_rounded,
                        size: 15,
                        color: AppColors.mutedText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        spot.walkTime,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (spot.distanceKm != null) ...[
                    const Text(
                      '•',
                      style: TextStyle(
                        color: AppColors.iconMuted,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${spot.distanceKm!.toStringAsFixed(1)} km',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const Text(
                    '•',
                    style: TextStyle(
                      color: AppColors.iconMuted,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  AvailabilityBadge(
                    availableSpots: spot.availableSpots,
                    compact: !showAvailabilityBadge,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Price and Book Now button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        CurrencyFormatter.formatWhole(spot.ratePerHour),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.darkText,
                        ),
                      ),
                      const Text(
                        '/hr',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                  PrimaryButton(
                    label: isFull ? 'View Info' : 'Book Now',
                    onPressed: onBookNow,
                    isExpanded: false,
                    height: 44,
                    borderRadius: AppRadius.md,
                    fontSize: 14,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
