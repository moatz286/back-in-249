import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final FocusNode inputFieldFocusNode3;

  final TextEditingController passwordController;

  const PasswordField(
      {super.key,
      required this.inputFieldFocusNode3,
      required this.passwordController});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true; // To toggle password visibility
  Icon _eyeIcon = const Icon(Icons.visibility_off); // Default eye icon

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
      _eyeIcon = _obscureText
          ? const Icon(Icons.visibility_off)
          : const Icon(Icons.visibility);
    });
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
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
        labelText: 'كلمة السر',
        suffixIcon: IconButton(
          icon: _eyeIcon,
          color: Colors.teal,
          onPressed: _togglePasswordVisibility,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
      ),
      validator: _validatePassword,
    );
  }
}
