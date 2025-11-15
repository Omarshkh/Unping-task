import 'package:flutter/material.dart';
import 'package:unping_ui/unping_ui.dart';

class NameInput extends StatelessWidget {
  final TextEditingController controller;
  final String? error;

  const NameInput({
    super.key,
    required this.controller,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Inputs.text(
          placeholder: "Full Name",
          controller: controller,
          errorText: error,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
