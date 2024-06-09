import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              onPressed: () => {},
              icon: const Icon(
                Icons.discord_rounded,
              ),
            )
          ],
          title: const Text('data'),
          centerTitle: true,
        ),
      ),
    );
  }
}
