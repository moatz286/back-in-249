import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Container detailsSection(BuildContext context, Map emojis,
    DateTime date, userData, String caption) {
  // Set to collect unique user IDs across all emojis
  Set<String> uniqueUserIds = {};

  emojis.forEach((key, value) {
    final userIds = value['userIds'] as List<dynamic>?;
    if (userIds != null) {
      uniqueUserIds.addAll(userIds.cast<String>()); // Add userIds to the set
    }
  });

  // Calculate the total number of unique user IDs
  final totalReactions = uniqueUserIds.length;

  // Theme colors and styles
  final textColor = Theme.of(context).textTheme.bodyLarge!.color; // Body text color from theme
  final captionTextColor = textColor ?? Colors.black; // Fallback in case of null

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: Theme.of(context).scaffoldBackgroundColor, // Use scaffold background color
      borderRadius: BorderRadius.circular(10), // Rounded corners for a modern look
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1), // Subtle shadow effect
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Number of likes
        Row(
          children: [
            DefaultTextStyle(
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor, // Ensure text color matches the theme
                  ),
              child: Text(
                '$totalReactions likes',
              ),
            ),
            const Spacer(),
            // Published date
            Text(
              DateFormat.yMMMd().format(date),
              style: TextStyle(fontSize: 12, color: textColor), // Using theme text color
            ),
          ],
        ),
        const SizedBox(height: 8),
        Column(
          children: <Widget>[
            ExpandableText(
              caption,
              // prefixText: userData["name"],
              prefixStyle: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor, // Prefix color matches theme
              ),
              expandText: 'show more',
              collapseText: 'show less',
              maxLines: 3,
              linkColor: Theme.of(context).primaryColor, // Link color matches the theme
              style: TextStyle(color: captionTextColor), // Caption text color from theme
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(),
      ],
    ),
  );
}