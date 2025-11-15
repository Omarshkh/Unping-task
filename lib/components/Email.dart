import 'package:flutter/material.dart';
import 'package:unping_ui/unping_ui.dart';

class EmailInput extends StatelessWidget {
  final TextEditingController controller;
  final String? error;

  const EmailInput({
    super.key,
    required this.controller,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Inputs.text(
          placeholder: "Email",
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          errorText: error,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
