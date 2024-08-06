import 'package:flutter/material.dart';

class ConfirmPasswordField extends StatelessWidget {
  final FocusNode inputFieldFocusNode4;
  
  final bool isSignUpMode;
  
  final TextEditingController confirmPasswordController;
  final TextEditingController passwordController;

  const ConfirmPasswordField({super.key, required this.inputFieldFocusNode4, required this.isSignUpMode, required this.confirmPasswordController, required this.passwordController});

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
            validator: (value) {
              if (value != passwordController.text) {
                // showErrorMessage(context, 'كلمات السر غير متطابقة');
                return 'كلمات السر غير متطابقة';
              }
              return null;
            },
          )
        : const SizedBox();
  }
}