import 'package:back_in_249/core/widgets/web_max_width.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:back_in_249/features/auth/pages/auth_page.dart';
import 'package:back_in_249/core/widgets/slide_item.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = false;

  void _onPageChanged(int page) {
    if (!mounted) return;
    setState(() {
      _currentPage = page;
    });
  }

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.hasClients && _pageController.page != null) {
        _onPageChanged(_pageController.page!.round());
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _navigateToAuth() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _markWelcomePageSeen();
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AuthPage(),
        ),
      );
    } catch (e) {
      // Handle error gracefully
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _markWelcomePageSeen() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenWelcomePage', true);
  }

  void _onDotTapped(int index) {
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return WebMaxWidth(
        maxWidth: 520,
        child: Scaffold(
          body: SafeArea(
            child: SizedBox(
              width: screenWidth,
              child: Stack(
                children: [
                  PageView(
                    controller: _pageController,
                    onPageChanged: _onPageChanged,
                    children: [
                      SlideItem(
                        title: AppLocalizations.of(context)!.welcomeTitle1,
                        description: AppLocalizations.of(context)!.welcomeDesc1,
                        image: "assets/images/image5.png",
                      ),
                      SlideItem(
                        title: AppLocalizations.of(context)!.welcomeTitle2,
                        description: AppLocalizations.of(context)!.welcomeDesc2,
                        image: "assets/images/image3.png",
                      ),
                      SlideItem(
                        title: AppLocalizations.of(context)!.welcomeTitle3,
                        description: AppLocalizations.of(context)!.welcomeDesc3,
                        image: "assets/images/image7.png",
                      ),
                    ],
                  ),

                  // Skip button on top right
                  PositionedDirectional(
                    top: 16,
                    end: 16,
                    child: TextButton(
                      onPressed: _navigateToAuth,
                      child: Text(
                        AppLocalizations.of(context)?.skip ?? 'Skip',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 8)
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Dot indicator at bottom
                  Positioned(
                    bottom: 80,
                    left: 0,
                    right: 0,
                    child: _buildDotIndicator(context),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: _currentPage == 2
              ? FloatingActionButton(
                  backgroundColor: Theme.of(context).primaryColor,
                  onPressed: _navigateToAuth,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator.adaptive(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.navigate_next),
                )
              : FloatingActionButton(
                  backgroundColor: Theme.of(context).primaryColor,
                  onPressed: () {
                    if (_pageController.hasClients) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: const Icon(Icons.navigate_next),
                ),
        ));
  }

  Widget _buildDotIndicator(BuildContext context) {
    const int dotCount = 3;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(dotCount, (index) {
        return GestureDetector(
          onTap: () => _onDotTapped(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            width: _currentPage == index ? 24 : 12,
            height: 12,
            decoration: BoxDecoration(
              color: _currentPage == index ? Colors.white : Colors.white38,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        );
      }),
    );
  }
}
