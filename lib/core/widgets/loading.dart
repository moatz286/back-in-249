import 'package:flutter/material.dart';

// Define a LoadingIndicator widget
class LoadingIndicator extends StatefulWidget {
  const LoadingIndicator({super.key});

  @override
  LoadingIndicatorState createState() => LoadingIndicatorState();
}

class LoadingIndicatorState extends State<LoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color backgroundColor = theme.cardColor; // Card color from the theme
    final Color loadingColor =
        theme.primaryColor; // Primary color from the theme

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor
                .withValues(alpha:0.10), // Uses card color for the loading background
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:0.2),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Center(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (Rect bounds) {
                    // Gradient that follows your theme color schemes; you can adjust as needed
                    return LinearGradient(
                      colors: [
                        loadingColor, // Primary color for the first gradient
                        Colors.black, // Neutral color for the middle
                        Colors.red // Custom color for emphasis
                      ],
                    ).createShader(bounds);
                  },
                  child: Text(
                    '249',
                    style: TextStyle(
                      fontSize: _animation.value * 60,
                      fontWeight: FontWeight.w800,
                      color: theme
                          .textTheme.bodyLarge!.color, // Text color from the theme
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
