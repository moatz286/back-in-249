import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // Import the generated localizations

class ConfirmPasswordField extends StatelessWidget {
  final FocusNode inputFieldFocusNode4;
  final bool isSignUpMode;
  final TextEditingController confirmPasswordController;
  final TextEditingController passwordController;
  final ThemeData theme;

  const ConfirmPasswordField({
    super.key,
    required this.inputFieldFocusNode4,
    required this.isSignUpMode,
    required this.confirmPasswordController,
    required this.passwordController,
    required this.theme,
  });

  String? _validateConfirmPassword(BuildContext context, String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.confirm_password_prompt; // Use localized string
    }
    if (value != passwordController.text) {
      return AppLocalizations.of(context)!.confirm_password_mismatch; // Use localized string
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return isSignUpMode
        ? TextFormField(
            controller: confirmPasswordController,
            obscureText: true,
            focusNode: inputFieldFocusNode4,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.label_confirm_password, // Use localized string
              labelStyle: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary),
              suffixIcon: const Icon(
                Icons.lock_reset,
                color: Colors.teal,
              ),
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
            validator: (String? value) => _validateConfirmPassword(context, value), // Passing context here
          )
        : const SizedBox();
  }
}