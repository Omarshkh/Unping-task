import 'package:flutter/material.dart';

class GenderSelector extends StatefulWidget {
  final void Function(String)? onChanged;
  final String? initialGender; // optional

  const GenderSelector({
    super.key,
    required this.onChanged,
    this.initialGender,
  });

  @override
  State<GenderSelector> createState() => _GenderSelectorState();
}

class _GenderSelectorState extends State<GenderSelector> {
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    _selectedGender = widget.initialGender;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: RadioListTile<String>(
            title: const Text("Male", style: TextStyle(color: Colors.white)),
            value: "Male",
            groupValue: _selectedGender,
            activeColor: Colors.blue,
            onChanged: (value) {
              setState(() {
                _selectedGender = value;
              });
              widget.onChanged?.call("Male");
            },
          ),
        ),
        Expanded(
          child: RadioListTile<String>(
            title: const Text("Female", style: TextStyle(color: Colors.white)),
            value: "Female",
            groupValue: _selectedGender,
            activeColor: Colors.pink,
            onChanged: (value) {
              setState(() {
                _selectedGender = value;
              });
              widget.onChanged?.call("Female");
            },
          ),
        ),
      ],
    );
  }
}
