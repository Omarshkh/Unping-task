import 'package:flutter/material.dart';
import 'package:unping_ui/unping_ui.dart';

class RegisterButton extends StatelessWidget {
  final VoidCallback onPressed;

  const RegisterButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Buttons.filled(
        text: "Register",
        backgroundColor: const Color.fromARGB(255, 22, 179, 190),
        borderColor: Colors.white,
        textColor: Colors.white,
        onPressed: onPressed,
      ),
    );
  }
}
