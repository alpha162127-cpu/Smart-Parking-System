import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'top_down_car_painter.dart';

class CustomMapView extends StatefulWidget {
  final VoidCallback? onLocatePressed;
  final VoidCallback? onPinSelected;

  const CustomMapView({
    super.key,
    this.onLocatePressed,
    this.onPinSelected,
  });

  @override
  State<CustomMapView> createState() => _CustomMapViewState();
}

class _CustomMapViewState extends State<CustomMapView> {
  bool isCarSelected = true;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Map Canvas
        Positioned.fill(
          child: CustomPaint(
            painter: _StreetVectorMapPainter(),
          ),
        ),

        // Route Polyline and Destination Pin
        Positioned.fill(
          child: CustomPaint(
            painter: _RouteAndPinsPainter(),
          ),
        ),

        // Car widget positioned on the road
        const Positioned(
          left: 170,
          top: 330,
          child: TopDownCarWidget(
            width: 38,
            height: 64,
            rotation: 0.38, // angled along road
          ),
        ),

        // Left Vehicle Type Switcher (Car / Scooter)
        Positioned(
          left: 20,
          top: 440,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFD3D8E0).withOpacity(0.85),
              borderRadius: BorderRadius.circular(16),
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
                // Car button
                GestureDetector(
                  onTap: () => setState(() => isCarSelected = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isCarSelected ? AppColors.primaryOrange : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.directions_car_filled_rounded,
                      color: isCarSelected ? Colors.white : const Color(0xFF6B7280),
                      size: 20,
                    ),
                  ),
                ),
                // Bike button
                GestureDetector(
                  onTap: () => setState(() => isCarSelected = false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: !isCarSelected ? AppColors.primaryOrange : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.two_wheeler_rounded,
                      color: !isCarSelected ? Colors.white : const Color(0xFF6B7280),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Right GPS / Locate Button
        Positioned(
          right: 20,
          top: 445,
          child: GestureDetector(
            onTap: widget.onLocatePressed,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.my_location_rounded,
                color: Color(0xFF6B7280),
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StreetVectorMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Background land
    final bgPaint = Paint()..color = const Color(0xFFF0F2F5);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Parks / Fields (e.g. Cricket Ground)
    final parkPaint = Paint()..color = const Color(0xFFE5EDE6);
    final parkRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.58, 120, size.width * 0.34, 110),
      const Radius.circular(16),
    );
    canvas.drawRRect(parkRect, parkPaint);

    // 3. Buildings / City Blocks (light soft grey geometric shapes)
    final blockPaint = Paint()..color = const Color(0xFFE9ECF0);
    // Left blocks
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
    // Center-left blocks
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
    // Right blocks
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.65, 300, 100, 120),
        const Radius.circular(6),
      ),
      blockPaint,
    );

    // 4. Roads (Wide white strips with thin stroke outlines)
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

    // 19th Avenue (Left vertical)
    final road19th = Path()
      ..moveTo(80, 0)
      ..lineTo(80, size.height);
    drawRoad(road19th, 20);

    // Jawaharlal Nehru Road (Main north-south diagonal)
    final roadJLN = Path()
      ..moveTo(95, 0)
      ..lineTo(95, 280)
      ..lineTo(140, 480)
      ..lineTo(150, size.height);
    drawRoad(roadJLN, 26);

    // 3rd Ave (Horizontal through center)
    final road3rd = Path()
      ..moveTo(0, 200)
      ..lineTo(size.width, 200);
    drawRoad(road3rd, 22);

    // 13th St (Top right horizontal)
    final road13th = Path()
      ..moveTo(190, 85)
      ..lineTo(size.width, 85);
    drawRoad(road13th, 20);

    // 7th St (Diagonal connecting down to Ashok Nagar)
    final road7th = Path()
      ..moveTo(230, 85)
      ..lineTo(230, 210)
      ..lineTo(210, 360)
      ..lineTo(150, 480);
    drawRoad(road7th, 22);

    // Ashok Nagar neighborhood cross streets
    final roadAshok = Path()
      ..moveTo(230, 280)
      ..lineTo(size.width, 280);
    drawRoad(roadAshok, 18);

    final road10th = Path()
      ..moveTo(0, 520)
      ..lineTo(size.width, 520);
    drawRoad(road10th, 22);

    // 5. Street Labels & Neighborhood typography
    void drawText(String text, Offset offset, {double fontSize = 10, FontWeight weight = FontWeight.w600, Color color = const Color(0xFF9CA3AF), double rotate = 0}) {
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

    // Street Names
    drawText('19th Avenue', const Offset(70, 160), rotate: -1.57, fontSize: 8.5);
    drawText('Jawaharlal Nehru Road', const Offset(104, 160), rotate: -1.57, fontSize: 8.5);
    drawText('3rd Ave', const Offset(150, 200), fontSize: 9);
    drawText('13th St', const Offset(270, 85), fontSize: 9);
    drawText('7th St', const Offset(245, 185), rotate: 1.1, fontSize: 8.5);
    drawText('10th Av', const Offset(145, 520), fontSize: 8.5);

    // Landmarks
    drawText('SDAT Cricket\nGround', const Offset(265, 165), fontSize: 9, weight: FontWeight.w500, color: const Color(0xFF78909C));

    // Area: ASHOK NAGAR
    drawText('ASHOK\nNAGAR', const Offset(280, 340), fontSize: 13, weight: FontWeight.w800, color: const Color(0xFFB0B7C3));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RouteAndPinsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Other Parking Spots (PS) in grey
    void drawInactivePSPin(Offset offset) {
      final pinBg = Paint()..color = const Color(0xFF9E9E9E);
      canvas.drawCircle(offset, 13, pinBg);

      const textSpan = TextSpan(
        text: 'PS',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      );
      final tp = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(offset.dx - tp.width / 2, offset.dy - tp.height / 2));
    }

    // Secondary Parking pins
    drawInactivePSPin(const Offset(120, 165));
    drawInactivePSPin(const Offset(236, 120));

    // Active Orange Route Polyline
    final routePaint = Paint()
      ..color = AppColors.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final routePath = Path();
    // From car position (approx 190, 350)
    routePath.moveTo(190, 350);
    routePath.lineTo(215, 330);
    routePath.lineTo(238, 230);
    routePath.lineTo(228, 215);

    canvas.drawPath(routePath, routePaint);

    // Destination Pin (Orange PS Pin with anchor)
    const destinationOffset = Offset(225, 215);

    // Glowing circle behind destination
    final glowPaint = Paint()..color = AppColors.primaryOrange.withOpacity(0.25);
    canvas.drawCircle(destinationOffset, 20, glowPaint);

    // Destination Pin body
    final activePinPaint = Paint()..color = AppColors.primaryOrange;
    canvas.drawCircle(destinationOffset, 15, activePinPaint);

    const destTextSpan = TextSpan(
      text: 'PS',
      style: TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    );
    final destTp = TextPainter(
      text: destTextSpan,
      textDirection: TextDirection.ltr,
    )..layout();
    destTp.paint(canvas, Offset(destinationOffset.dx - destTp.width / 2, destinationOffset.dy - destTp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
