import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/theme_provider.dart';

class TermsOfServicePage extends ConsumerWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Terms of Service"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Terms of Service for Back in 249",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: themeState.isDarkMode
                      ? Colors.black87
                      : theme.appBarTheme.backgroundColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Effective Date: 20/10/2024",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: themeState.isDarkMode
                      ? Colors.black87
                      : theme.appBarTheme.backgroundColor,
                ),
              ),
              const SizedBox(height: 16),
              _buildSectionTitle("1. Acceptance of Terms", context, theme, themeState),
              _buildList(
                [
                  "By using the App, you affirm that you are at least 13 years old or have the consent of a parent or guardian. If you do not meet this age requirement, you must not use our App."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("2. User Account", context, theme, themeState),
              _buildList(
                [
                  "To access certain features of the App, you may need to create an account. You agree to provide accurate, current, and complete information during registration.",
                  "You are responsible for all activities that occur under your account."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("3. User Content", context, theme, themeState),
              _buildList(
                [
                  "By uploading photos or any other content to the App, you grant us a non-exclusive, royalty-free, worldwide license to use, reproduce, publish, and distribute that content for the purposes of operating and promoting the App.",
                  "You retain ownership of any intellectual property rights that you hold in your content."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("Child Safety", context, theme, themeState),
              _buildList(
                [
                  "Back in 249 has zero tolerance for Child Sexual Abuse and Exploitation (CSAE). Uploading, sharing or requesting any content that sexualises, exploits or endangers minors is strictly prohibited.",
                  "Such content is removed, the account is permanently banned, and confirmed child sexual abuse material is reported to NCMEC and/or the relevant authorities.",
                  "Report it with the Report option on any post, or email back.in.249@gmail.com. Full standards: https://mobile-back-in-249.web.app/child-safety.html"
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("4. Privacy Policy", context, theme, themeState),
              _buildList(
                [
                  "Your privacy is essential to us. Please review our Privacy Policy, which explains how we collect, use, and share your information when you use our App."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("5. Termination", context, theme, themeState),
              _buildList(
                [
                  "We reserve the right to suspend or terminate your access to the App at any time for any reason, including a breach of these Terms of Service."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("6. Disclaimers", context, theme, themeState),
              _buildList(
                [
                  "The App is provided on an 'as-is' and 'as-available' basis. We do not warrant that the App will be uninterrupted or error-free."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("7. Limitation of Liability", context, theme,themeState),
              _buildList(
                [
                  "To the fullest extent permitted by law, we shall not be liable for any indirect, incidental, special, consequential, or punitive damages arising out of or related to your use of the App."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("8. Changes to the Terms", context, theme, themeState),
              _buildList(
                [
                  "We may modify these terms from time to time. We will notify you of any changes by posting the new terms on this page."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("9. Governing Law", context, theme, themeState),
              _buildList(
                [
                  "These terms shall be governed by and construed in accordance with the laws of [Your Location], without regard to its conflict of law principles."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("10. Contact Us", context, theme, themeState),
              _buildList(
                [
                  "If you have any questions about these Terms of Service, please contact us:",
                  "Email: back.in.249@gmail.com"
                ],
                context,
                theme,
                themeState
              ),
              const SizedBox(height: 16),
              const Text(
                "By using our App, you agree to these Terms of Service.",
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, BuildContext context, ThemeData theme, ThemeState themeState) {

    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: themeState.isDarkMode ? theme.canvasColor : theme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildList(List<String> items, BuildContext context, ThemeData theme, ThemeState themeState) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  "• $item",
                  style: TextStyle(
                    color: themeState.isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ))
          .toList(),
    );
  }
}