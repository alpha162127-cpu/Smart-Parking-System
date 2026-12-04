import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/custom_bottom_sheet.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../shared/models/booking_model.dart';
import '../../../../shared/widgets/dashed_divider.dart';

class ParkingConfirmedScreen extends StatelessWidget {
  final BookingModel? booking;
  final VoidCallback onBackToHome;
  final VoidCallback? onClearPass;

  const ParkingConfirmedScreen({
    super.key,
    required this.booking,
    required this.onBackToHome,
    this.onClearPass,
  });

  @override
  Widget build(BuildContext context) {
    final activeBooking = booking;

    if (activeBooking == null) {
      return Scaffold(
        backgroundColor: AppColors.cardBg,
        appBar: CustomAppBar(
          title: 'QR Pass',
          onBack: onBackToHome,
        ),
        body: SafeArea(
          child: EmptyStateWidget(
            icon: Icons.qr_code_2_rounded,
            title: 'No active parking ticket',
            subtitle:
                'Select a parking spot from Explore or Search and complete a demo booking to view your QR pass.',
            actionLabel: 'Explore Parking',
            onAction: onBackToHome,
          ),
        ),
      );
    }

    final formattedDate = DateTimeUtils.formatBookingDate(activeBooking.date);
    final demoQrPayload =
        'DEMO_PASS|ref:${activeBooking.bookingId}|lot:${activeBooking.parkingName}|slot:${activeBooking.slotNumber}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Parking Pass',
        onBack: onBackToHome,
        actions: [
          if (onClearPass != null)
            IconButton(
              tooltip: 'Clear demo ticket',
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.mutedText,
              ),
              onPressed: onClearPass,
            ),
          TextButton(
            onPressed: () => _showHelpDialog(context),
            child: const Text(
              'Help',
              style: TextStyle(
                color: AppColors.primaryOrange,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              // Professional Parking Ticket Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderGrey),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Top Ticket Status Strip
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryOrangeSurface,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(23),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 18,
                                  color: AppColors.primaryOrange,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    activeBooking.bookingId,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warningBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              activeBooking.statusLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryOrangeDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // QR Code & Prototype Notice
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.subtleBorder),
                            ),
                            child: QrImageView(
                              data: demoQrPayload,
                              version: QrVersions.auto,
                              size: 180.0,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppColors.darkText,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(color: AppColors.borderGrey),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: AppColors.mutedText,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Local demonstration QR code only. Not backend-verified or valid for real gate access.',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      height: 1.35,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Perforated Divider with Ticket Cutouts
                    SizedBox(
                      height: 24,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 18),
                            child: DashedDivider(
                              dashWidth: 6,
                              dashGap: 4,
                              color: AppColors.borderGrey,
                            ),
                          ),
                          Positioned(
                            left: -12,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.borderGrey),
                              ),
                            ),
                          ),
                          Positioned(
                            right: -12,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.borderGrey),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Ticket Metadata Body
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Booking Reference Row with Copy
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'BOOKING REFERENCE',
                                    style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 0.7,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    activeBooking.bookingId,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                tooltip: 'Copy reference',
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 18,
                                  color: AppColors.mutedText,
                                ),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: activeBooking.bookingId,
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Booking reference copied to clipboard',
                                      ),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Parking Name, Address & Directions Stub
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      activeBooking.parkingName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      activeBooking.parkingAddress,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.mutedText,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              InkWell(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Directions will launch external maps in a future sprint.',
                                      ),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOrangeSurface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.directions_rounded,
                                    color: AppColors.primaryOrange,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Date & Time Window Box
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.subtleBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${activeBooking.durationHours} hour${activeBooking.durationHours == 1 ? '' : 's'} reserved (demo)',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$formattedDate • ${activeBooking.formattedTimeRange}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Vehicle & Cost Rows
                          _buildDetailRow(
                            'Vehicle',
                            activeBooking.vehicleNumber?.isNotEmpty == true
                                ? activeBooking.vehicleNumber!
                                : 'Not set',
                            trailingBadge: Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lightGrey,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    activeBooking.carType.icon,
                                    size: 13,
                                    color: AppColors.bodyText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    activeBooking.carType.name,
                                    style: const TextStyle(
                                      color: AppColors.bodyText,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Assigned bay',
                            activeBooking.slotNumber,
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            'Estimated fee',
                            CurrencyFormatter.formatWhole(
                              activeBooking.totalCost,
                            ),
                            trailingBadge: Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryOrangeSurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Unpaid Demo',
                                style: TextStyle(
                                  color: AppColors.primaryOrangeDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SecondaryButton(
                label: 'Back to Map',
                onPressed: onBackToHome,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Widget? trailingBadge,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.secondaryText,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
              ),
              if (trailingBadge != null) trailingBadge,
            ],
          ),
        ),
      ],
    );
  }

  void _showHelpDialog(BuildContext context) {
    CustomBottomSheet.show(
      context: context,
      builder: (context) {
        return CustomBottomSheet(
          showHandle: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Demo Pass Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'This QR pass is generated locally in the Flutter prototype for UI demonstration. Gate verification and payment settlement will be connected in later backend sprints.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Close',
                height: 48,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
