import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The multicolour Google "G" mark, drawn in code (Material Icons has no
/// brand logos -- `g_mobiledata` is just a letter on a blank background).
class GoogleGIcon extends StatelessWidget {
  final double size;
  const GoogleGIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _GPainter()),
      );
}

class _GPainter extends CustomPainter {
  const _GPainter();

  static const _blue = Color(0xFF4285F4);
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.2;
    final rect = Rect.fromCircle(
        center: Offset(s / 2, s / 2), radius: s / 2 - stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Angles in degrees, 0 = 3 o'clock, clockwise positive.
    double rad(double deg) => deg * math.pi / 180;
    void arc(double start, double sweep, Color c) =>
        canvas.drawArc(rect, rad(start), rad(sweep), false, p..color = c);

    arc(-145, 95, _red); // top
    arc(145, 70, _yellow); // left
    arc(55, 90, _green); // bottom
    arc(-5, 60, _blue); // lower right

    // Horizontal bar of the G.
    canvas.drawRect(
        Rect.fromLTWH(s * 0.5, s * 0.5 - stroke / 2, s * 0.47, stroke),
        Paint()..color = _blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
