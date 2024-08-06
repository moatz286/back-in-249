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

  @override
  Widget build(BuildContext context) {
    return isSignUpMode
        ? TextFormField(
            controller: nameController,
            // textAlign: TextAlign.end,
            focusNode: inputFieldFocusNode1,
            decoration: InputDecoration(
              label: const Text(
                'الاسم',
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              // suffix: const Text('الاسم',textAlign: TextAlign.right),
              suffixIcon: const Icon(Icons.person, color: Colors.teal),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
            ),
            validator: (value) {
              if (value!.isEmpty) {
                // showErrorMessage(context, 'الرجاء ادخال الأ/سم');
                return 'الرجاء ادخال الأسم';
              }
              return null;
            },
          )
        : const SizedBox();
  }
}
