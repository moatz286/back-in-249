import 'package:flutter/material.dart';

import '../../helpers/user_provider.dart';

void showLogoutMenu(BuildContext context, UserProvider userProvider) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SizedBox(
          height: 200,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                InkWell(
                  onTap: () async {
                    await userProvider.signOut();
                    if(!context.mounted) return;
                    Navigator.of(context).pop();
                  },
                  child: const ListTile(
                    leading: Icon(Icons.exit_to_app_outlined),
                    title: Text('تسجيل الخروج'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
