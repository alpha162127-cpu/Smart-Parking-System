import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/models/parking_spot.dart';
import '../../../../shared/widgets/top_down_car_painter.dart';

/// Simulated vector map prototype preserving the original CustomPainter roads
/// while plotting sample [ParkingSpot] markers and route paths dynamically.
class CustomMapView extends StatelessWidget {
  final List<ParkingSpot> spots;
  final ParkingSpot? selectedSpot;
  final ValueChanged<ParkingSpot>? onSpotSelected;
  final TransformationController? transformationController;
  final bool isCarSelected;

  const CustomMapView({
    super.key,
    required this.spots,
    this.selectedSpot,
    this.onSpotSelected,
    this.transformationController,
    this.isCarSelected = true,
  });

  Offset _spotToCanvasOffset(ParkingSpot spot, Size size) {
    final centerX = size.width * 0.54;
    final centerY = size.height * 0.36;
    final dx = (centerX + spot.longitudeOffset * size.width * 0.62)
        .clamp(44.0, size.width - 44.0);
    final dy = (centerY - spot.latitudeOffset * size.height * 0.42)
        .clamp(110.0, size.height * 0.56);
    return Offset(dx, dy);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final vehicleOffset = Offset(size.width * 0.46, size.height * 0.44);
        final selectedOffset = selectedSpot != null
            ? _spotToCanvasOffset(selectedSpot!, size)
            : null;

        return InteractiveViewer(
          transformationController: transformationController,
          minScale: 0.85,
          maxScale: 2.2,
          boundaryMargin: const EdgeInsets.all(60),
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Stack(
              children: [
                // Base vector street map
                Positioned.fill(
                  child: CustomPaint(
                    painter: _StreetVectorMapPainter(),
                  ),
                ),

                // Dynamic route polyline from vehicle to selected marker
                if (selectedOffset != null)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RoutePainter(
                        start: vehicleOffset,
                        end: selectedOffset,
                      ),
                    ),
                  ),

                // Simulated vehicle marker on road
                Positioned(
                  left: vehicleOffset.dx - 19,
                  top: vehicleOffset.dy - 32,
                  child: isCarSelected
                      ? const TopDownCarWidget(
                          width: 38,
                          height: 64,
                          rotation: 0.38,
                        )
                      : Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.darkText,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.two_wheeler_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                ),

                // Interactive parking markers from SampleParkingData
                ...spots.map((spot) {
                  final offset = _spotToCanvasOffset(spot, size);
                  final isSelected = selectedSpot?.id == spot.id;
                  final isFull = spot.availableSpots <= 0;

                  return Positioned(
                    left: offset.dx - 34,
                    top: offset.dy - 24,
                    child: GestureDetector(
                      onTap: () => onSpotSelected?.call(spot),
                      child: AnimatedScale(
                        scale: isSelected ? 1.08 : 0.96,
                        duration: const Duration(milliseconds: 180),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryOrange
                                    : (isFull
                                        ? AppColors.mutedText
                                        : AppColors.cardBg),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : (isFull
                                          ? Colors.white
                                          : AppColors.borderGrey),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isSelected
                                            ? AppColors.primaryOrange
                                            : Colors.black)
                                        .withOpacity(isSelected ? 0.35 : 0.14),
                                    blurRadius: isSelected ? 12 : 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white.withOpacity(0.22)
                                          : (isFull
                                              ? Colors.white.withOpacity(0.18)
                                              : AppColors.primaryOrangeSurface),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'PS',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w900,
                                        color: isSelected || isFull
                                            ? Colors.white
                                            : AppColors.primaryOrange,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isFull
                                        ? 'Full'
                                        : CurrencyFormatter.formatWhole(
                                            spot.ratePerHour,
                                          ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected || isFull
                                          ? Colors.white
                                          : AppColors.darkText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryOrange
                                    : (isFull
                                        ? AppColors.mutedText
                                        : AppColors.darkText),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StreetVectorMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF0F2F5);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final parkPaint = Paint()..color = const Color(0xFFE5EDE6);
    final parkRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.58, 120, size.width * 0.34, 110),
      const Radius.circular(16),
    );
    canvas.drawRRect(parkRect, parkPaint);

    final blockPaint = Paint()..color = const Color(0xFFE9ECF0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(15, 80, 50, 180),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(15, 290, 50, 160),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(110, 110, 80, 70),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(110, 220, 80, 90),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.65, 300, 100, 120),
        const Radius.circular(6),
      ),
      blockPaint,
    );

    final roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final roadBorderPaint = Paint()
      ..color = const Color(0xFFD6DBE2)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void drawRoad(Path path, double width) {
      roadBorderPaint.strokeWidth = width + 2.0;
      canvas.drawPath(path, roadBorderPaint);
      roadPaint.strokeWidth = width;
      canvas.drawPath(path, roadPaint);
    }

    final road19th = Path()
      ..moveTo(80, 0)
      ..lineTo(80, size.height);
    drawRoad(road19th, 20);

    final roadJLN = Path()
      ..moveTo(95, 0)
      ..lineTo(95, 280)
      ..lineTo(140, 480)
      ..lineTo(150, size.height);
    drawRoad(roadJLN, 26);

    final road3rd = Path()
      ..moveTo(0, 200)
      ..lineTo(size.width, 200);
    drawRoad(road3rd, 22);

    final road13th = Path()
      ..moveTo(190, 85)
      ..lineTo(size.width, 85);
    drawRoad(road13th, 20);

    final road7th = Path()
      ..moveTo(230, 85)
      ..lineTo(230, 210)
      ..lineTo(210, 360)
      ..lineTo(150, 480);
    drawRoad(road7th, 22);

    final roadAshok = Path()
      ..moveTo(230, 280)
      ..lineTo(size.width, 280);
    drawRoad(roadAshok, 18);

    final road10th = Path()
      ..moveTo(0, 520)
      ..lineTo(size.width, 520);
    drawRoad(road10th, 22);

    void drawText(
      String text,
      Offset offset, {
      double fontSize = 10,
      FontWeight weight = FontWeight.w600,
      Color color = AppColors.iconMuted,
      double rotate = 0,
    }) {
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      if (rotate != 0) {
        canvas.rotate(rotate);
      }
      final textSpan = TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          letterSpacing: 0.5,
        ),
      );
      final tp = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    drawText('19th Avenue', const Offset(70, 160), rotate: -1.57, fontSize: 8.5);
    drawText(
      'Jawaharlal Nehru Road',
      const Offset(104, 160),
      rotate: -1.57,
      fontSize: 8.5,
    );
    drawText('3rd Ave', const Offset(150, 200), fontSize: 9);
    drawText('13th St', const Offset(270, 85), fontSize: 9);
    drawText('7th St', const Offset(245, 185), rotate: 1.1, fontSize: 8.5);
    drawText('10th Av', const Offset(145, 520), fontSize: 8.5);

    drawText(
      'SDAT Cricket\nGround',
      const Offset(265, 165),
      fontSize: 9,
      weight: FontWeight.w500,
      color: const Color(0xFF78909C),
    );

    drawText(
      'ASHOK\nNAGAR',
      const Offset(280, 340),
      fontSize: 13,
      weight: FontWeight.w800,
      color: const Color(0xFFB0B7C3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainter extends CustomPainter {
  final Offset start;
  final Offset end;

  const _RoutePainter({
    required this.start,
    required this.end,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final routePaint = Paint()
      ..color = AppColors.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final midX = (start.dx + end.dx) / 2 + 18;
    final midY = (start.dy + end.dy) / 2;

    final routePath = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(midX, midY, end.dx, end.dy);

    canvas.drawPath(routePath, routePaint);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) {
    return oldDelegate.start != start || oldDelegate.end != end;
  }
}
