import 'package:flutter/material.dart';

class InputField extends StatelessWidget {
  const InputField({
    super.key,
    required this.controller,
    this.enabled = true,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      maxLines: 5,
      minLines: 3,
      textInputAction: TextInputAction.newline,
      decoration: const InputDecoration(
        hintText: 'Enter text to summarize…',
        labelText: 'Input',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
    );
  }
}
