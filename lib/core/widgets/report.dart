import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';


class Report extends StatelessWidget {
  final String id;
  final String type;
  final Function reportFunction;
  const Report({super.key, required this.reportFunction, required this.id, required this.type});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return  Container(
          padding: const EdgeInsets.all(16.0),
          color: Theme.of(context).appBarTheme.backgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(title: Text(
                type == "Report user" ? "Report user" : localizations!.report_post,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),),
              
              const SizedBox(height: 10),
              ListTile(
                title: Text(localizations!.spam),
                onTap: () {
                      Navigator.of(context).pop(); // Close the bottom sheet

                  reportFunction( id, 'Spam');
                },
              ),
              ListTile(
                title: Text(localizations.inappropriate_content),
                onTap: () {
                      Navigator.of(context).pop(); // Close the bottom sheet

                  reportFunction(id, 'Inappropriate Content');
                },
              ),
              ListTile(
                title: Text(localizations.harassment),
                onTap: () {
                      Navigator.of(context).pop(); // Close the bottom sheet

                  reportFunction(id, 'Harassment');
                },
              ),
              ListTile(
                title: Text(localizations.violence_racism),
                onTap: () {
                      Navigator.of(context).pop(); // Close the bottom sheet

                  reportFunction(id, 'Violence or racism');
                },
              ),
              // Add more report options as needed
            ],
          ),
        );
  }
}
