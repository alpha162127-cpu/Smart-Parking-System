import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../shared/widgets/top_down_car_painter.dart';

class WelcomeGateSheet extends StatelessWidget {
  final String parkingName;
  final VoidCallback onShowQRCode;

  const WelcomeGateSheet({
    super.key,
    required this.parkingName,
    required this.onShowQRCode,
  });

  @override
  Widget build(BuildContext context) {
    return CustomBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 4),
          Container(
            height: 120,
            alignment: Alignment.center,
            child: const TopDownCarWidget(
              width: 72,
              height: 120,
              rotation: 0,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Welcome to $parkingName',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Your local demonstration pass is ready.\nGenerate the prototype QR ticket below.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Show QR Pass',
            onPressed: onShowQRCode,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
