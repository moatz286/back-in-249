import 'package:flutter/material.dart';

class EmailField extends StatelessWidget {
  final TextEditingController emailController;

  final FocusNode inputFieldFocusNode2;

  const EmailField(
      {super.key,
      required this.emailController,
      required this.inputFieldFocusNode2});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: emailController,
      focusNode: inputFieldFocusNode2,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'البريد الألكتروني',
        suffixIcon: const Icon(Icons.email, color: Colors.teal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
      ),
      validator: (value) {
        if (value!.isEmpty && !value.contains('@')) {
          // showErrorMessage(context, 'الرجاء ادخال بريد الكتروني صالح');
          return 'الرجاء ادخال بريد الكتروني صالح';
        }
        return null;
      },
    );
  }
}
