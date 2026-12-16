import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:back_in_249/core/theme/theme.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/core/widgets/nubian_band.dart';

class AboutAppPage extends ConsumerStatefulWidget {
  const AboutAppPage({super.key});

  @override
  ConsumerState<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends ConsumerState<AboutAppPage> {
  int _selectedRating = 0;

  void _copyEmailToClipboard(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: "back.in.249@gmail.com"));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Email copied to clipboard!")),
    );
  }

  void _launchURL() async {
    const url = 'https://back-in-249.web.app';
    if (await canLaunchUrl(url as Uri)) {
      await launchUrl(url as Uri);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _openPlayStoreRating() async {
    const playStoreUrl =
        'https://play.google.com/store/apps/details?id=com.t2h2soft.back_in_249';
    if (await canLaunchUrl(playStoreUrl as Uri)) {
      await launchUrl(playStoreUrl as Uri);
    } else {
      throw 'Could not launch $playStoreUrl';
    }
  }

  void _setRating(int rating) {
    setState(() {
      _selectedRating = rating;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            "Thank you for your feedback! You rated: $_selectedRating stars"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("About Back in 249"),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              // The logo: the Khartoum skyline as a silhouette over the
              // two Niles (drawn by tool/brand/build.py). In dark mode the
              // bare skyline, without its tile, as it is large here.
              Center(
                child: Image.asset(
                  themeState.isDarkMode
                      ? 'assets/images/logo_mark_bare.png'
                      : 'assets/images/logo_mark.png',
                  height: 120,
                  semanticLabel: 'Back in 249 logo',
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'رجّعنا لسودان زمان',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: themeState.isDarkMode
                        ? BrandColors.gold
                        : BrandColors.terracotta,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const NubianBand(
                height: 8,
                colors: [
                  BrandColors.terracotta,
                  BrandColors.gold,
                  BrandColors.tealLight,
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "Back in 249",
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                "Version: 1.2.3",
                style: TextStyle(
                  color: themeState.isDarkMode
                      ? BrandColors.sand
                      : theme.appBarTheme.backgroundColor,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                "Description:",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                "Back in 249 is an innovative app designed to take you on a journey back in time. "
                "Share different pictures, connect with fellow time travelers, and experience memories of Sudan like never before.",
                style: TextStyle(
                    fontSize: 16,
                    color: themeState.isDarkMode
                        ? BrandColors.sand
                        : theme.primaryColor),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                "Key Features:",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                "- Share Pictures and photos\n"
                "- Connect with friends\n"
                "- Share experiences\n"
                "- Discover exeptinal memories \n"
                "- Notifications and updates",
                style: TextStyle(
                    fontSize: 16,
                    color: themeState.isDarkMode
                        ? BrandColors.sand
                        : theme.primaryColor),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                "Credits:",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              Text(
                "- Design:\n"
                "- Connect with friends\n"
                "- Share experiences\n"
                "- Discover exeptinal memories \n"
                "- Notifications and updates",
                style: TextStyle(
                    fontSize: 16,
                    color: themeState.isDarkMode
                        ? BrandColors.sand
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _copyEmailToClipboard(context),
                child: const Text(
                  "Support: back.in.249@gmail.com",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _launchURL,
                child: const Text(
                  "Website: www.back-in-249.com",
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.blue,
                      decoration: TextDecoration.underline),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                "Feedback:",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < _selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => _setRating(index + 1),
                  );
                }),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _openPlayStoreRating,
                child: const Text("Rate Us on Play Store"),
              ),
              const SizedBox(height: 16),
              Text(
                "Thank you for using Back in 249! We appreciate your support.",
                style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: themeState.isDarkMode
                        ? BrandColors.sand
                        : theme.primaryColor),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
