import 'package:flutter/material.dart';
import 'package:unpin_task/Screens/Success_Screen.dart';
import 'package:unpin_task/components/Email.dart';
import 'package:unpin_task/components/FullName.dart';
import 'package:unpin_task/components/Gender.dart';
import 'package:unpin_task/components/Password.dart';
import 'package:unpin_task/components/Remember_me.dart';
import 'package:unpin_task/components/background.dart';
import 'package:unpin_task/components/button.dart';
import 'package:unpin_task/components/title_text.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  bool rememberMe = false;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final repassController = TextEditingController();

  String? nameError;
  String? emailError;
  String? passError;
  String? gender;

  bool validate() {
    bool ok = true;

    setState(() {
      if (nameController.text.isEmpty) {
        nameError = "Full name required";
        ok = false;
      } else {
        nameError = null;
      }

      if (emailController.text.isEmpty) {
        emailError = "Email is required";
        ok = false;
      } else if (!RegExp(
        r'^[^@]+@[^@]+\.[^@]+',
      ).hasMatch(emailController.text)) {
        emailError = "Invalid email";
        ok = false;
      } else {
        emailError = null;
      }

      if (passController.text.length < 6) {
        passError = "Password must be at least 6 characters";
        ok = false;
      } else if (passController.text != repassController.text) {
        passError = "Passwords do not match";
        ok = false;
      } else {
        passError = null;
      }
    });

    return ok;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundImage(),

          Center(
            child: Container(
              width: 450,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const TitleText(),
                  const SizedBox(height: 20),

                  NameInput(controller: nameController, error: nameError),
                  const SizedBox(height: 20),

                  GenderSelector(onChanged: (value) => gender = value),
                  const SizedBox(height: 20),

                  EmailInput(controller: emailController, error: emailError),
                  const SizedBox(height: 20),

                  PasswordInput(controller: passController, error: passError),
                  const SizedBox(height: 20),

                  PasswordInput(
                    placeholder: "Re-enter Password",
                    controller: repassController,
                    error: passError,
                    showStrength: false,
                  ),

                  const SizedBox(height: 20),

                  RememberMeToggle(
                    value: rememberMe,
                    onChanged: (v) => setState(() => rememberMe = v),
                  ),
                  const SizedBox(height: 20),

                  RegisterButton(
                    onPressed: () {
                      if (validate()) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SuccessScreen(fullname: nameController.text),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
