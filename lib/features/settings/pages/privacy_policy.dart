import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/theme/theme_provider.dart';

class PrivacyPolicyPage extends ConsumerWidget {
  const PrivacyPolicyPage({super.key});

  @override
Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: themeState.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Privacy Policy"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(
                "Privacy Policy for Back in 249",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: themeState.isDarkMode ? Colors.black87 : theme.appBarTheme.backgroundColor
                ),
              ),
              const SizedBox(height: 16),
               Text("Effective Date: 20/10/2024",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: themeState.isDarkMode ? Colors.black87 : theme.appBarTheme.backgroundColor)),
              const SizedBox(height: 16),
              _buildSectionTitle("1. Information We Collect",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "Personal Information: Name, email address, profile picture, any other information you choose to provide while creating your account.",
                  "User Content: Images and photos you upload, comments, messages, or any other content you share through the app.",
                  "Usage Data: Information about how you use the app, including IP address, browser type, device type, and log data."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("2. How We Use Your Information",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "To provide and maintain our App and its features.",
                  "To personalize your experience and improve our App.",
                  "To communicate with you, including sending updates and marketing communications.",
                  "To monitor the usage of our App.",
                  "To detect, prevent, and address technical issues.",
                  "To comply with legal obligations and protect our rights."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("3. Sharing Your Information",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "With Other Users: Any content you share may be visible to other users of the App.",
                  "With Service Providers: We may employ third-party companies to facilitate our App. These third parties have access to your Personal Information only to perform tasks on our behalf.",
                  "Legal Obligations: We may disclose your information if required by law."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("4. User Control and Choices",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "Account Information: You can access and update your account information at any time through the App settings.",
                  "Content Removal: You can delete images and other content you’ve shared through the App.",
                  "Marketing Communications: You can opt out of receiving marketing emails by contacting us directly."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("5. Security of Your Information",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "We take reasonable steps to help protect your personal information from loss, theft, misuse, and unauthorized access. However, no method of transmission over the Internet is 100% secure."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("6. Children’s Privacy",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "Our App is not intended for children under the age of 13. We do not knowingly collect personally identifiable information from anyone under 13. If we become aware that we have collected personal data from a child under 13, we will take steps to remove that information from our servers."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle("7. Changes to This Privacy Policy",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page."
                ],
                context,
                theme,
                themeState
              ),
              _buildSectionTitle(
                "8. Contact Us",
                context,
                theme,
                themeState
              ),
              _buildList(
                [
                  "If you have any questions or concerns about this Privacy Policy, please contact us:",
                  "Email: back.in.249@gmail.com"
                ],
                context,
                theme,
                themeState
              ),
              const SizedBox(height: 16),
              const Text(
                "By using our App, you consent to the collection and use of your information as described in this Privacy Policy.",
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

  Widget _buildSectionTitle(
      String title, BuildContext context, ThemeData theme, ThemeState themeState) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: themeState.isDarkMode
                ? theme.canvasColor
                : theme.primaryColor),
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
                      color: themeState.isDarkMode
                          ? Colors.white
                          : Colors.black87),
                ),
              ))
          .toList(),
    );
  }
}
