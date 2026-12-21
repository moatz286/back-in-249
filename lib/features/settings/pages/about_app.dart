import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:back_in_249/core/theme/theme.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';
import 'package:back_in_249/core/utils/app_version.dart';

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
      SnackBar(content: Text(AppLocalizations.of(context)!.aboutEmailCopied)),
    );
  }

  void _launchURL() async {
    final url = Uri.parse('https://back-in-249.web.app');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _openPlayStoreRating() async {
    final playStoreUrl = Uri.parse(
        'https://play.google.com/store/apps/details?id=com.t2h2soft.back_in_249');
    if (await canLaunchUrl(playStoreUrl)) {
      await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
    }
  }

  void _setRating(int rating) {
    setState(() {
      _selectedRating = rating;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.aboutRatedThanks),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l.aboutTitle),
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
                "${l.versionLabel}: ${ref.watch(appVersionProvider).value ?? ''}",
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
                l.aboutDescriptionTitle,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                l.aboutDescription,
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
                l.aboutFeaturesTitle,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                l.aboutFeatures,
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
                l.aboutCreditsTitle,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: themeState.isDarkMode
                        ? theme.canvasColor
                        : theme.primaryColor),
              ),
              Text(
                l.aboutCredits,
                style: TextStyle(
                    fontSize: 16,
                    color: themeState.isDarkMode
                        ? BrandColors.sand
                        : theme.primaryColor),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _copyEmailToClipboard(context),
                child: Text(
                  "${l.aboutSupport}: back.in.249@gmail.com",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _launchURL,
                child: Text(
                  "${l.aboutWebsite}: back-in-249.web.app",
                  style: const TextStyle(
                      fontSize: 16,
                      color: Colors.blue,
                      decoration: TextDecoration.underline),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                l.aboutFeedbackTitle,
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
                    tooltip: AppLocalizations.of(context)!.a11yRate(index + 1),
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
                child: Text(l.aboutRatePlay),
              ),
              const SizedBox(height: 16),
              Text(
                l.aboutThanks,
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
