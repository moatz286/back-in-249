import 'package:flutter/material.dart';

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

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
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
              labelText: 'تأكيد كلمة السر',
              labelStyle: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary), // Use theme for label styling
              suffixIcon: const Icon(
                Icons.lock_reset,
                color: Colors.teal,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.primaryColorLight), // Use theme for enabled border color
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.primaryColor, width: 2.0), // Use theme for focused border color
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.colorScheme.error), // Use theme for error border color
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.colorScheme.error, width: 2.0), // Use theme for focused error border color
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0), // Padding for better spacing
            ),
            validator: _validateConfirmPassword,
          )
        : const SizedBox();
  }
}