import 'package:flutter/material.dart';
import 'package:unping_ui/unping_ui.dart';

class RememberMeToggle extends StatelessWidget {
  final bool value;
  final Function(bool) onChanged;

  const RememberMeToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Remember Me",
            style: TextStyle(color: Colors.white, fontSize: 16)),
        ToggleSwitch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.teal,
        )
      ],
    );
  }
}
