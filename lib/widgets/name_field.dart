import 'package:flutter/material.dart';

class NameField extends StatelessWidget {
  final bool isSignUpMode;

  final TextEditingController nameController;

  final FocusNode inputFieldFocusNode1;

  const NameField(
      {super.key,
      required this.isSignUpMode,
      required this.nameController,
      required this.inputFieldFocusNode1});

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your name';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return isSignUpMode
        ? TextFormField(
            controller: nameController,
            focusNode: inputFieldFocusNode1,
            decoration: InputDecoration(
              label: const Text(
                'الاسم',
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              suffixIcon: const Icon(
                Icons.person,
                color: Colors.teal,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
            ),
            validator: _validateName,
          )
        : const SizedBox();
  }
}
