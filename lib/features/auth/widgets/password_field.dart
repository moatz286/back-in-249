import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final FocusNode inputFieldFocusNode3;
  final TextEditingController passwordController;
  final ThemeData theme;

  const PasswordField({
    super.key,
    required this.inputFieldFocusNode3,
    required this.passwordController,
    required this.theme,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true; // To toggle password visibility
  Icon _eyeIcon = const Icon(Icons.visibility_off); // Default eye icon

  void _togglePasswordVisibility() {
    if(!mounted) return;
    setState(() {
      _obscureText = !_obscureText;
      _eyeIcon = _obscureText
          ? const Icon(Icons.visibility_off)
          : const Icon(Icons.visibility);
    });
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.error_enter_password; // Use localized string
    }
    if (value.length < 6) {
      return AppLocalizations.of(context)!.error_password_length; // Use localized string
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.passwordController,
      obscureText: _obscureText,
      focusNode: widget.inputFieldFocusNode3,
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)!.label_password, // Use localized string
        labelStyle: widget.theme.textTheme.bodyLarge?.copyWith(color: widget.theme.colorScheme.secondary),
        suffixIcon: IconButton(
          tooltip: AppLocalizations.of(context)!.a11yTogglePassword,
          icon: _eyeIcon,
          color: Colors.teal,
          onPressed: _togglePasswordVisibility,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: widget.theme.primaryColorLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: widget.theme.primaryColor, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: widget.theme.colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
          borderSide: BorderSide(color: widget.theme.colorScheme.error, width: 2.0),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
      ),
      validator: _validatePassword,
    );
  }
}