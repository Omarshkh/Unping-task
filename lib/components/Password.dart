import 'package:flutter/material.dart';
import 'package:unping_ui/unping_ui.dart';

class PasswordInput extends StatelessWidget {
  final TextEditingController controller;
  final String? error;
  final bool showStrength;
  final String placeholder;

  const PasswordInput({
    super.key,
    required this.controller,
    required this.error,
    this.showStrength = true,
    this.placeholder = "Password",
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Inputs.password(
          placeholder: placeholder,
          controller: controller,
          errorText: error,
          
          showStrengthIndicator: showStrength,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
