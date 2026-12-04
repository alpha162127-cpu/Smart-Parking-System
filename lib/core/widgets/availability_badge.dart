import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';

class AvailabilityBadge extends StatelessWidget {
  final int availableSpots;
  final bool compact;

  const AvailabilityBadge({
    super.key,
    required this.availableSpots,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAvailable = availableSpots > 0;
    final bool isLow = availableSpots > 0 && availableSpots <= 5;

    final Color bgColor;
    final Color fgColor;

    if (!isAvailable) {
      bgColor = AppColors.errorBg;
      fgColor = AppColors.errorRed;
    } else if (isLow) {
      bgColor = AppColors.warningBg;
      fgColor = AppColors.primaryOrangeDark;
    } else {
      bgColor = AppColors.successBg;
      fgColor = AppColors.successText;
    }

    final String label = isAvailable ? '$availableSpots spots' : 'Full';

    if (compact) {
      return Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: isAvailable ? AppColors.mutedText : AppColors.errorRed,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fgColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
