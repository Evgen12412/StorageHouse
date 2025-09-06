import 'package:flutter/material.dart';

class ButtonNext extends StatelessWidget {
  final VoidCallback? onPressed;

  const ButtonNext({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: onPressed != null ? Colors.blue : Colors.grey,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Далее"),
          SizedBox(width: 8),
          Icon(Icons.arrow_forward),
        ],
      ),
    );
  }
}