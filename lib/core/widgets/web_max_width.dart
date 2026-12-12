import 'package:flutter/material.dart';

/// Centers [child] and caps its width. On phones (narrower than [maxWidth])
/// it is a no-op, so it only changes the layout on wide web/desktop windows.
class WebMaxWidth extends StatelessWidget {
  const WebMaxWidth({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
