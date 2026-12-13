import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/colors.dart';

class SunIllustration extends StatelessWidget {
  const SunIllustration({
    super.key,
    this.width = 180,
    this.height = 110,
    this.showHills = true,
  });

  final double width;
  final double height;
  final bool showHills;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SunHillsPainter(
          sunColor: colors.sun,
          hill1Color: colors.hill1,
          hill2Color: colors.hill2,
          showHills: showHills,
        ),
      ),
    );
  }
}

class _SunHillsPainter extends CustomPainter {
  _SunHillsPainter({
    required this.sunColor,
    required this.hill1Color,
    required this.hill2Color,
    required this.showHills,
  });

  final Color sunColor;
  final Color hill1Color;
  final Color hill2Color;
  final bool showHills;

  @override
  void paint(Canvas canvas, Size size) {
    final sunCenter = Offset(size.width * 0.5, size.height * 0.42);
    final sunRadius = math.min(size.width, size.height) * 0.22;

    final sunPaint = Paint()..color = sunColor;
    canvas.drawCircle(sunCenter, sunRadius, sunPaint);

    // Short rays around the sun
    final rayPaint = Paint()
      ..color = sunColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const rayCount = 8;
    for (var i = 0; i < rayCount; i++) {
      final angle = (2 * math.pi / rayCount) * i;
      final start = Offset(
        sunCenter.dx + math.cos(angle) * (sunRadius + 6),
        sunCenter.dy + math.sin(angle) * (sunRadius + 6),
      );
      final end = Offset(
        sunCenter.dx + math.cos(angle) * (sunRadius + 13),
        sunCenter.dy + math.sin(angle) * (sunRadius + 13),
      );
      canvas.drawLine(start, end, rayPaint);
    }

    if (!showHills) return;

    // Back hill
    final hill1 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.48,
        size.width * 0.65,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.82,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(hill1, Paint()..color = hill1Color);

    // Front hill
    final hill2 = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.64,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(hill2, Paint()..color = hill2Color);
  }

  @override
  bool shouldRepaint(_SunHillsPainter oldDelegate) =>
      oldDelegate.sunColor != sunColor ||
      oldDelegate.hill1Color != hill1Color ||
      oldDelegate.hill2Color != hill2Color ||
      oldDelegate.showHills != showHills;
}
