import 'package:flutter/material.dart';

import 'package:back_in_249/core/theme/theme.dart';

/// The band of painted triangles from the walls and doorways of Nubian
/// houses in the north of Sudan, also along the bridge deck in the app's logo.
///
/// [NubianBand] draws it as a strip; [NubianBandBorder] paints it along the
/// bottom edge of any [Material] shape, which is how every app bar gets it
/// through the theme.
void paintNubianBand(Canvas canvas, Rect rect, {List<Color>? colors}) {
  final palette = colors ?? BrandColors.band;
  final h = rect.height;
  // Triangles a little wider than tall, fitted so the band ends on a whole one.
  final count = (rect.width / (h * 1.6)).floor().clamp(1, 10000);
  final step = rect.width / count;
  final paint = Paint()..isAntiAlias = true;
  for (var i = 0; i < count; i++) {
    final x = rect.left + i * step;
    paint.color = palette[i % palette.length];
    canvas.drawPath(
      Path()
        ..moveTo(x, rect.bottom)
        ..lineTo(x + step / 2, rect.top)
        ..lineTo(x + step, rect.bottom)
        ..close(),
      paint,
    );
  }
}

class NubianBand extends StatelessWidget {
  const NubianBand({super.key, this.height = 8, this.colors});

  final double height;
  final List<Color>? colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _NubianBandPainter(colors)),
    );
  }
}

class _NubianBandPainter extends CustomPainter {
  _NubianBandPainter(this.colors);

  final List<Color>? colors;

  @override
  void paint(Canvas canvas, Size size) =>
      paintNubianBand(canvas, Offset.zero & size, colors: colors);

  @override
  bool shouldRepaint(covariant _NubianBandPainter old) => old.colors != colors;
}

/// A rectangle with the Nubian band painted inside its bottom edge.
class NubianBandBorder extends ShapeBorder {
  const NubianBandBorder({this.height = 5, this.colors});

  final double height;
  final List<Color>? colors;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.height <= height) return;
    paintNubianBand(
      canvas,
      Rect.fromLTRB(rect.left, rect.bottom - height, rect.right, rect.bottom),
      colors: colors,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      NubianBandBorder(height: height * t, colors: colors);
}
