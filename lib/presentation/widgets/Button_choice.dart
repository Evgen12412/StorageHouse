import 'package:flutter/material.dart';

class ButtonChoice extends StatelessWidget {
  final VoidCallback onPressed;

  const ButtonChoice({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed, 
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFF111111),
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFF111111)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Выберите папку"),
          SizedBox(width: 8),
          Icon(Icons.folder_open),
        ],
      ),
    );
  }
}