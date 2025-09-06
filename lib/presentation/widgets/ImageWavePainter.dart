import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class ImageWavePainter extends CustomPainter {
  final ui.Image? image;

  ImageWavePainter({required this.image});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    
    // Создаем путь для волны
    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.25, size.height * 0.5,
      size.width * 0.5, size.height * 0.7,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height * 0.9,
      size.width, size.height * 0.7,
    );
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    path.close();

    // Применяем маску для всего контента
    canvas.clipPath(path);

    // 1. Сначала рисуем серый фон
    paint.color = const Color(0xFF8C8C8C); // Серый цвет #8C8C8C
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // 2. Затем рисуем изображение поверх (если оно есть)
    if (image != null) {
      final src = Rect.fromLTWH(0, 0, image!.width.toDouble(), image!.height.toDouble());
      final dst = Rect.fromLTWH(0, 0, size.width, size.height);
      canvas.drawImageRect(image!, src, dst, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}