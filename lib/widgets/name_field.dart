import 'package:flutter/material.dart';

class NameField extends StatelessWidget {
  final bool isSignUpMode;
  final TextEditingController nameController;
  final FocusNode inputFieldFocusNode1;
  final ThemeData theme;

  const NameField({
    super.key,
    required this.isSignUpMode,
    required this.nameController,
    required this.inputFieldFocusNode1,
    required this.theme,
  });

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
              labelText: 'الاسم',
              labelStyle: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary), // Use theme for label color
              suffixIcon: const Icon(
                Icons.person,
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
            validator: _validateName,
          )
        : const SizedBox();
  }
}