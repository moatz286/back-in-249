import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // Import the generated localizations

class EmailField extends StatelessWidget {
  final TextEditingController emailController;
  final FocusNode inputFieldFocusNode2;
  final ThemeData theme;

  const EmailField({
    super.key,
    required this.emailController,
    required this.inputFieldFocusNode2,
    required this.theme,
  });

  String? _validateEmail(BuildContext context,String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.error_enter_email; // Use localized string
    }
    // Basic email validation
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return AppLocalizations.of(context)!.error_invalid_email; // Use localized string
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: emailController,
      focusNode: inputFieldFocusNode2,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.label_email, // Use localized string
        labelStyle: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary),
        suffixIcon: const Icon(Icons.email, color: Colors.teal),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: theme.primaryColorLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: theme.primaryColor, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: theme.colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: theme.colorScheme.error, width: 2.0),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
      ),
      validator: (String? value) =>  _validateEmail(context,value),
    );
  }
}