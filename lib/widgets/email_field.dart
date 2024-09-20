import 'package:flutter/material.dart';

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

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    // Basic email validation
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'Please enter a valid email address';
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
        labelText: 'البريد الألكتروني',
        labelStyle: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary), // Use theme for label style
        suffixIcon: const Icon(Icons.email, color: Colors.teal),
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
      validator: _validateEmail,
    );
  }
}