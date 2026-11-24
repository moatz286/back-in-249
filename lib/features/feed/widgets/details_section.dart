import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/models/post.dart';
import 'package:flutter/material.dart';
import 'package:expandable_text/expandable_text.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/theme/theme_provider.dart';

class DetailsSection extends ConsumerStatefulWidget {
  final PostModel post;

  const DetailsSection({
    super.key,
    required this.post
  });

  @override
  ConsumerState<DetailsSection> createState() => _DetailsSectionState();
}

class _DetailsSectionState extends ConsumerState<DetailsSection> {
  @override
  void initState() {
    super.initState();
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
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge!.color;
    final themeState = ref.watch(themeProvider);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
        final post = widget.post;

    return Container(
      key: UniqueKey(),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 20 : 10, vertical: isLandscape ? 16 : 8),
      decoration: BoxDecoration(
        color: themeState.isDarkMode
            ? theme.appBarTheme.backgroundColor
            : theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DefaultTextStyle(
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                child: Text(
                  localizations!
                      .label_Reactions(post.totalReactions.toString()),
                  // ''
                ),
              ),
              const Spacer(),
              Text(
                DateFormat.yMMMd().format(post.timestamp),
                style: TextStyle(
                    fontSize: isLandscape ? 14 : 12,
                    fontWeight: FontWeight.w500,
                    color: textColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            children: <Widget>[
              ExpandableText(
                post.caption,
                prefixText: capitalizeName(post.name),
                prefixStyle: TextStyle(
                  fontSize: isLandscape ? 20 : 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
                expandText: localizations.label_show_more,
                collapseText: AppLocalizations.of(context)!.label_show_less,
                maxLines: 3,
                linkColor: Theme.of(context).primaryColor,
                style: TextStyle(
                    color: textColor, fontSize: isLandscape ? 16 : 14),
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
