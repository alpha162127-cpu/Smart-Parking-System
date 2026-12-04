import 'package:flutter/material.dart';

class TopDownCarWidget extends StatelessWidget {
  final double width;
  final double height;
  final double rotation; // in radians

  const TopDownCarWidget({
    super.key,
    this.width = 40,
    this.height = 70,
    this.rotation = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: CustomPaint(
        size: Size(width, height),
        painter: _CarPainter(),
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w / 2, h / 2 + 3),
        width: w * 0.92,
        height: h * 0.95,
      ),
      Radius.circular(w * 0.28),
    );
    canvas.drawRRect(shadowRect, shadowPaint);

    // Wheels / Tires
    final tirePaint = Paint()..color = const Color(0xFF222222);
    final tireW = w * 0.14;
    final tireH = h * 0.22;
    // Front wheels
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, h * 0.16, tireW, tireH),
        const Radius.circular(3),
      ),
      tirePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - tireW, h * 0.16, tireW, tireH),
        const Radius.circular(3),
      ),
      tirePaint,
    );
    // Rear wheels
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, h * 0.65, tireW, tireH),
        const Radius.circular(3),
      ),
      tirePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w - tireW, h * 0.65, tireW, tireH),
        const Radius.circular(3),
      ),
      tirePaint,
    );

    // Car Body (Aerodynamic white sedan shape)
    final bodyPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final bodyBorderPaint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final bodyPath = Path();
    final bodyRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, 0, w * 0.84, h),
      Radius.circular(w * 0.28),
    );
    bodyPath.addRRect(bodyRRect);
    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(bodyPath, bodyBorderPaint);

    // Side Mirrors
    final mirrorPaint = Paint()..color = Colors.white;
    final mirrorBorder = Paint()
      ..color = const Color(0xFFB0B7C3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    // Left mirror
    final leftMirror = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.01, h * 0.28, w * 0.10, h * 0.07),
      const Radius.circular(3),
    );
    canvas.drawRRect(leftMirror, mirrorPaint);
    canvas.drawRRect(leftMirror, mirrorBorder);

    // Right mirror
    final rightMirror = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.89, h * 0.28, w * 0.10, h * 0.07),
      const Radius.circular(3),
    );
    canvas.drawRRect(rightMirror, mirrorPaint);
    canvas.drawRRect(rightMirror, mirrorBorder);

    // Front Windshield (Dark glass)
    final glassPaint = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.fill;

    final frontGlassPath = Path();
    frontGlassPath.moveTo(w * 0.20, h * 0.32);
    frontGlassPath.quadraticBezierTo(w * 0.5, h * 0.26, w * 0.80, h * 0.32);
    frontGlassPath.lineTo(w * 0.75, h * 0.42);
    frontGlassPath.quadraticBezierTo(w * 0.5, h * 0.40, w * 0.25, h * 0.42);
    frontGlassPath.close();
    canvas.drawPath(frontGlassPath, glassPaint);

    // Sunroof / Roof Outline
    final roofPaint = Paint()
      ..color = const Color(0xFF37474F)
      ..style = PaintingStyle.fill;
    final roofRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.25, h * 0.46, w * 0.50, h * 0.18),
      const Radius.circular(4),
    );
    canvas.drawRRect(roofRRect, roofPaint);

    // Rear Windshield
    final rearGlassPath = Path();
    rearGlassPath.moveTo(w * 0.24, h * 0.69);
    rearGlassPath.quadraticBezierTo(w * 0.5, h * 0.68, w * 0.76, h * 0.69);
    rearGlassPath.lineTo(w * 0.72, h * 0.78);
    rearGlassPath.quadraticBezierTo(w * 0.5, h * 0.81, w * 0.28, h * 0.78);
    rearGlassPath.close();
    canvas.drawPath(rearGlassPath, glassPaint);

    // Headlights (Subtle yellowish glow / white accents)
    final lightPaint = Paint()..color = const Color(0xFFFFF9C4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.02, w * 0.16, h * 0.04),
        const Radius.circular(2),
      ),
      lightPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.70, h * 0.02, w * 0.16, h * 0.04),
        const Radius.circular(2),
      ),
      lightPaint,
    );

    // Taillights (Red)
    final tailPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.94, w * 0.18, h * 0.035),
        const Radius.circular(2),
      ),
      tailPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.68, h * 0.94, w * 0.18, h * 0.035),
        const Radius.circular(2),
      ),
      tailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
