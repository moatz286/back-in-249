// import 'package:flutter/material.dart';

// class LoadingIndicator extends StatefulWidget {
//   const LoadingIndicator({super.key});

//   @override
//   LoadingIndicatorState createState() => LoadingIndicatorState();
// }

// class LoadingIndicatorState extends State<LoadingIndicator> with TickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _animation;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     );
//     _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
//     _animation.addListener(() {
//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: ShaderMask(
//                     blendMode: BlendMode.srcIn,
//                     shaderCallback: (Rect bounds) {
//                       return const LinearGradient(
//                         colors: [Colors.red, Colors.black, Colors.green],
//                       ).createShader(bounds);
//                     },
//                     child:  Text(
//                       '249',
//                       style: TextStyle(fontSize: _animation.value * 16,),
//                     ),
//                   ),
//     );
//   }
// }

import 'package:flutter/material.dart';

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
    return Container(
      color: Colors.black.withOpacity(0.1), // Semi-transparent background
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        colors: [Colors.red, Colors.black, Colors.green],
                      ).createShader(bounds);
                    },
                    child:  Text(
                      '249',
                      style: TextStyle(fontSize: _animation.value * 60, fontWeight: FontWeight.w800),
                    ),
                  );
              },
            ),
            // SizedBox(width: 8), // Space between letters
            // for (var i = 0; i < 3; i++)
            //   AnimatedBuilder(
            //     animation: _animation,
            //     builder: (context, child) {
            //       return Text(
            //         '.',
            //         style: TextStyle(
            //           fontSize: _animation.value * 20,
            //           color: Colors.white,
            //         ),
            //       );
            //     },
            //   ),
          ],
        ),
      ),
    );
  }
}