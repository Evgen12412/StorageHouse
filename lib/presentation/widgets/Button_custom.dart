import 'package:flutter/material.dart';

class ButtonCustom extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final IconData icon;
  final double spacing;
  final Color backgroundColor;
  final Color textColor;
  final Color iconColor;
  final Color borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const ButtonCustom({
    super.key, 
    required this.onPressed,
    required this.text,
    required this.icon,
    this.spacing = 8.0,
    this.backgroundColor = const Color(0xFF111111),
    this.textColor = Colors.white,
    this.iconColor = Colors.white,
    this.borderColor = const Color(0xFF111111),
    this.borderRadius = 8.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed, 
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor,
        backgroundColor: backgroundColor,
        side: BorderSide(color: borderColor),
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: spacing),
          Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ],
      ),
    );
  }
}