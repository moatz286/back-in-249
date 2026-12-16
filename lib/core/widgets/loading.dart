import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A ring swept in the Sudanese flag's colors (red, white, black, green)
/// that slowly rotates around the logo -- replaces the plain
/// pulsing-scale animation with something that reads as Sudanese rather
/// than generic.
class _FlagRingPainter extends CustomPainter {
  _FlagRingPainter(this.rotation);

  final double rotation;

  static const _colors = [
    Color(0xFFD21034), // red
    Colors.white,
    Colors.black,
    Color(0xFF007A3D), // green
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final strokeWidth = size.width * 0.045;
    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = size.center(Offset.zero);

    final sweep = SweepGradient(
      startAngle: 0,
      endAngle: math.pi * 2,
      transform: GradientRotation(rotation),
      colors: [..._colors, _colors.first],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    final paint = Paint()
      ..shader = sweep.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _FlagRingPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}

// Define a LoadingIndicator widget
class LoadingIndicator extends StatefulWidget {
  const LoadingIndicator({super.key});

  @override
  LoadingIndicatorState createState() => LoadingIndicatorState();
}

class LoadingIndicatorState extends State<LoadingIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _breatheController;
  late final Animation<double> _breathe;
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    // Slower, smoother "breathing" in place of the old 1s linear pulse.
    _breatheController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat(reverse: true);
    _breathe = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOutSine),
    );

    _ringController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color backgroundColor = theme.cardColor;

    // No Scaffold here -- this widget is embedded inline wherever a loading
    // state is needed (often inside a Column, as in main.dart's launch
    // screen), and Scaffold always tries to fill all available space. Nested
    // inside a Column that gives unbounded height, that crashes with
    // "RenderCustomMultiChildLayoutBox was given an infinite size" on every
    // app launch. Center doesn't have that problem -- it sizes to its child
    // when given unbounded constraints -- so callers that need a background
    // or safe-area margin should provide their own Scaffold/SafeArea.
    return Center(
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(28),
        child: SizedBox(
          width: 110,
          height: 110,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _ringController,
                builder: (context, child) => CustomPaint(
                  size: const Size(110, 110),
                  painter:
                      _FlagRingPainter(_ringController.value * math.pi * 2),
                ),
              ),
              AnimatedBuilder(
                animation: _breathe,
                // The logo, breathing inside the flag ring. It is small
                // here, so dark mode keeps a tile: the white one.
                child: Image.asset(
                  Theme.of(context).brightness == Brightness.dark
                      ? 'assets/images/logo_mark_dark.png'
                      : 'assets/images/logo_mark.png',
                  height: 62,
                  semanticLabel: 'Back in 249',
                ),
                builder: (context, child) {
                  return Transform.scale(
                    scale: _breathe.value,
                    child: child,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
