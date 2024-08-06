import 'package:flutter/material.dart';

class PasswordField extends StatelessWidget {
  final FocusNode inputFieldFocusNode3;
  
  final TextEditingController passwordController;

  const PasswordField({super.key, required this.inputFieldFocusNode3, required this.passwordController});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: passwordController,
      obscureText: true,
      focusNode: inputFieldFocusNode3,
      decoration: InputDecoration(
        labelText: 'كلمة السر',
        suffixIcon: const Icon(Icons.lock, color: Colors.teal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
      ),
      validator: (value) {
        if (value!.isEmpty || value.length > 6) {
          // showErrorMessage(context, 'الرجاء أدخال كلمة السر');
          return 'الرجاء أدخال كلمة السر';
        }
        return null;
      },
    );
  }
}