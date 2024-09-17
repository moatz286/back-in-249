import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/profile.dart';
import '../helpers/user_provider.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Search"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: "Search for users",
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              onChanged: (text) {
                // Search for users
                userProvider.searchUsers(text);
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: userProvider.searchResults.length,
                itemBuilder: (context, index) {
                  final user = userProvider.searchResults[index];
                  return ListTile(
                    title: Text(
                      user.name,
                    ),
                    subtitle: Text(user.email),
                    onTap: () {
                      // Navigate to profile page
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (context) => ProfilePage(
                                  userId: user.id,
                                )),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
