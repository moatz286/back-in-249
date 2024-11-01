import 'package:flutter/material.dart';
import 'package:expandable_text/expandable_text.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart'; 

import '../../providers/emoji_provider.dart';
import '../../providers/theme_provider.dart';

class DetailsSection extends StatefulWidget {
  final String postId;
  final DateTime date;
  final String name;
  final String caption;
  final int totalReactions;
  const DetailsSection(
      {super.key,
      required this.postId,
      required this.date,
      required this.name,
      required this.caption,
      required this.totalReactions});

  @override
  State<DetailsSection> createState() => _DetailsSectionState();
}


class _DetailsSectionState extends State<DetailsSection> {
  late EmojisProvider _emojisProvider;
  

  @override
  void initState() {
    super.initState();
    _emojisProvider = Provider.of<EmojisProvider>(context, listen: false);
    _emojisProvider.fetchPostReactions(widget.postId);
  }
  String capitalizeName(String name) {
    return name.split(' ').map((word) {
      return word.isEmpty
          ? ''
          : word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
  @override
  Widget build(BuildContext context) {
        final localizations = AppLocalizations.of(context);
    // Theme colors and styles
    final theme = Theme.of(context);
    final textColor = theme
        .textTheme
        .bodyLarge!
        .color; // Body text color from theme
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Container(
      key: UniqueKey(),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? theme.appBarTheme.backgroundColor : theme
            .scaffoldBackgroundColor, // Use scaffold background color
        borderRadius:
            BorderRadius.circular(10), // Rounded corners for a modern look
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
                  localizations!.label_likes(widget.totalReactions.toString())
                ),
              ),
              const Spacer(),
              // Published date
              Text(
                DateFormat.yMMMd().format(widget.date),
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w500, color: textColor), // Using theme text color
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            children: <Widget>[
              ExpandableText(
                widget.caption,
                prefixText:  capitalizeName(widget.name), //: userData.name,
                prefixStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor, // Prefix color matches theme
                ),
                expandText: localizations.label_show_more,
                collapseText: AppLocalizations.of(context)!.label_show_less,
                maxLines: 3,
                linkColor: Theme.of(context)
                    .primaryColor, // Link color matches the theme
                style: TextStyle(
                    color: textColor,), // Caption text color from theme
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
        ],
      ),
    );
  }
}
