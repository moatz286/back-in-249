import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../pages/auth_page.dart';
import '../widgets/slide_item.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _onPageChanged(int page) {
    if(!mounted) return;
    setState(() {
      _currentPage = page;
    });
  }

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      _onPageChanged(_pageController.page!.round());
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView(
              controller: _pageController,
              children: const [
                SlideItem(
                  title: "Back in +249",
                  description:
                      "Bring back our awesome memories in Sudan!",
                  image: "assets/image5.png", // Replace with your image path
                ),
                SlideItem(
                  title: "Connect with your friends",
                  description:
                      "Follow your friends to share your beautiful moments & memories.",
                  image: "assets/image3.png", // Replace with your image path
                ),
                SlideItem(
                  title: "Get Started Now",
                  description: "Sign up to take a trip down in the memories lane.",
                  image: "assets/image7.png", // Replace with your image path
                ),
              ],
            ),
            Positioned(
              bottom: 12,
              left: MediaQuery.of(context).size.width / 2.5,
              child: _buildDotIndicator(context),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: () {
          _markWelcomePageSeen();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const AuthPage(),
            ),
          );
        },
        child: const Icon(Icons.navigate_next),
      ),
    );
  }

  Future<void> _markWelcomePageSeen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenWelcomePage', true);
  }

  Widget _buildDotIndicator(BuildContext context) {
    int dotCount = 3; // Number of pages
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(dotCount, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? Theme.of(context).primaryColor
                : Colors.grey[300],
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}