
import 'package:flutter/material.dart';

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return  const Scaffold(
      // backgroundColor: Colors.transparent,
        body: SafeArea(child: Column(
          children: [
            Center(
                    child:  CircularProgressIndicator(),
                  ),
          ],
        ),
          
        ));
  }
}
