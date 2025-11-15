import 'package:flutter/material.dart';
import 'package:unpin_task/components/background.dart';
import 'package:unping_ui/unping_ui.dart';

class SuccessScreen extends StatelessWidget {
  final String fullname;
  const SuccessScreen({super.key, required this.fullname});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundImage(),
          Center(
            child: Container(
              width: 450,
              height: 300,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 80,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Registration Successful!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      " Welcome, $fullname",

                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Buttons.filled(
                      text: "Go Back",
                      backgroundColor: const Color.fromARGB(255, 22, 179, 190),
                      borderColor: Colors.white,
                      textColor: Colors.white,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
