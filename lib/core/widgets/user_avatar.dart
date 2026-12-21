import 'package:back_in_249/core/utils/capitlize_name.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A circular avatar that falls back to initials-on-color when
/// [profilePicUrl] is missing *or when the image fails to load*.
///
/// Every avatar site in the app previously used `CircleAvatar.backgroundImage`
/// with `CachedNetworkImageProvider`, which has no error callback -- the
/// initials fallback only ever triggered on an empty URL string, never on a
/// failed load. During a live device test with Firebase Storage returning
/// HTTP 402 for every image, that meant every avatar in the app rendered as
/// a blank circle. This uses `CachedNetworkImage` (the widget, which does
/// support `errorWidget`) instead.
class UserAvatar extends StatelessWidget {
  final String? profilePicUrl;
  final String name;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const UserAvatar({
    super.key,
    required this.profilePicUrl,
    required this.name,
    this.radius = 20,
    this.backgroundColor,
    this.foregroundColor,
  });

  String get _initial =>
      name.trim().isNotEmpty ? firstChar(name.trim()).toUpperCase() : '?';

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? const Color(0xFF0F7D52);
    final url = profilePicUrl;

    if (url == null || url.isEmpty) {
      return _initialsCircle(bgColor);
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        placeholder: (context, url) => _initialsCircle(bgColor),
        errorWidget: (context, url, error) => _initialsCircle(bgColor),
      ),
    );
  }

  Widget _initialsCircle(Color bgColor) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      child: Text(
        _initial,
        style: TextStyle(
          fontSize: radius * 0.55,
          fontWeight: FontWeight.bold,
          color: foregroundColor ?? Colors.white,
        ),
      ),
    );
  }
}
