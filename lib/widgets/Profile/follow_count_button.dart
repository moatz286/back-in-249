import 'package:flutter/material.dart';

TextButton buildFollowCountButton(String label, VoidCallback onTap, BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Theme.of(context).textTheme.bodyLarge!.color),
      ),
    );
  }
