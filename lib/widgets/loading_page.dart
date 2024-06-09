import 'dart:ui';

import 'package:flutter/material.dart';

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: Colors.transparent,
        body: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0.5,sigmaY: 0.3),
          child: const SafeArea(child: Center(
                  child:  CircularProgressIndicator(),
                ),
            
          ),
        ));
  }
}
