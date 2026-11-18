import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../widgets/top_down_car_painter.dart';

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 28),

          // Car illustration container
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

          // Title
          Text(
            'Welcome to $parkingName',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E2022),
            ),
          ),

          const SizedBox(height: 10),

          // Subtitle
          const Text(
            'Scan QR code at the gate to book your parking\nslot for today.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF6B7280),
            ),
          ),

          const SizedBox(height: 28),

          // Show QR Code Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onShowQRCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Show QR code',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
