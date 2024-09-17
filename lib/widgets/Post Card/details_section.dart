import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Container detailsSection(BuildContext context, Map emojis,
    DateTime date, String name, String caption) {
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
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //number of likes
        Row(
          children: [
            DefaultTextStyle(
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              child: Text(
                '$totalReactions likes',
              ),
            ),

            const Spacer(),

            //published date
            Text(
              DateFormat.yMMMd().format(
                date,
              ),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),

        const SizedBox(
          height: 8,
        ),

        Column(
          children: <Widget>[
            ExpandableText(
              caption,
              prefixText: name,
              prefixStyle: const TextStyle(fontWeight: FontWeight.bold),
              expandText: 'show more',
              collapseText: 'show less',
              maxLines: 3,
              linkColor: Colors.blue,
            ),
          ],
        ),
        const SizedBox(
          height: 20,
        ),
        const Divider(),
      ],
    ),
  );
}
