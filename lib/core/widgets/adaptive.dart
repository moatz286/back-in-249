import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// True when the UI should follow iOS / macOS conventions.
bool isCupertinoPlatform(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

/// A button for the `actions` of an [AlertDialog.adaptive]: a
/// [CupertinoDialogAction] on iOS / macOS, a [TextButton] elsewhere.
class AdaptiveDialogAction extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;

  /// Paints the label red (Cupertino: destructive action).
  final bool destructive;

  const AdaptiveDialogAction({
    super.key,
    required this.onPressed,
    required this.child,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CupertinoDialogAction(
        onPressed: onPressed,
        isDestructiveAction: destructive,
        child: child,
      );
    }
    return TextButton(
      onPressed: onPressed,
      style: destructive
          ? TextButton.styleFrom(foregroundColor: Colors.redAccent)
          : null,
      child: child,
    );
  }
}
