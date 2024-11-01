import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // Import the generated localizations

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

  String? _validateName(BuildContext context,String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.error_enter_name; // Use localized string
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
              labelText: AppLocalizations.of(context)!.label_name, // Use localized string
              labelStyle: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary),
              suffixIcon: const Icon(
                Icons.person,
                color: Colors.teal,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.primaryColorLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.primaryColor, width: 2.0),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.colorScheme.error),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20.0),
                borderSide: BorderSide(color: theme.colorScheme.error, width: 2.0),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
            ),
            validator: (String? value) =>  _validateName(context,value),
          )
        : const SizedBox();
  }
}