import 'package:flutter/material.dart';


class WavePainter extends CustomPainter {

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Начинаем с левого нижнего угла
    path.moveTo(0, size.height);
    
    // Рисуем первую волну
    path.quadraticBezierTo(
      size.width * 0.25, size.height - 40,
      size.width * 0.5, size.height - 20,
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height,
      size.width, size.height - 30,
    );
    
    // Завершаем путь
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    path.close();

    canvas.drawPath(path, paint);

    // Вторая волна (более светлая)
    final paint2 = Paint()
      ..color = Colors.blue.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(0, size.height);
    
    path2.quadraticBezierTo(
      size.width * 0.3, size.height - 60,
      size.width * 0.6, size.height - 40,
    );
    path2.quadraticBezierTo(
      size.width * 0.8, size.height - 20,
      size.width, size.height - 50,
    );
    
    path2.lineTo(size.width, 0);
    path2.lineTo(0, 0);
    path2.close();

    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}