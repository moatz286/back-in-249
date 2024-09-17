import 'package:flutter/material.dart';

class ConfirmPasswordField extends StatelessWidget {
  final FocusNode inputFieldFocusNode4;
  final bool isSignUpMode;
  final TextEditingController confirmPasswordController;
  final TextEditingController passwordController;

  const ConfirmPasswordField({
    super.key,
    required this.inputFieldFocusNode4,
    required this.isSignUpMode,
    required this.confirmPasswordController,
    required this.passwordController,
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
              suffixIcon: const Icon(
                Icons.lock_reset,
                color: Colors.teal,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
            ),
            validator: _validateConfirmPassword,
          )
        : const SizedBox();
  }
}
