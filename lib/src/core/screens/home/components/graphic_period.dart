import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vitaloria/src/core/theme/light.dart';

final List<double> angles = [0.2, 0.4, 0.6, 0.8, 1.0, 1.2, 1.4, 1.6, 1.8, 2.0, 2.2, 2.4, 2.6, 2.8, 3.0, 3.2, 3.4, 3.6, 3.8, 4.0, 4.2, 4.4, 4.6, 4.8, 5.0, 5.2, 5.4];

class GraphicPeriod extends StatelessWidget {
  const GraphicPeriod({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 260.w,
          height: 260.w,
          child: CustomPaint(
            painter: CycleProgressPainter(),
          ),
        ),
      ],
    );
  }
}

class CycleProgressPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 40;

    // **📍 Dibujar los segmentos**
    final List<Map<String, dynamic>> segments = [
      {
        "color": Colors.grey.shade300,
        "start": -pi / 2,
        "sweep": 5.4,
      },
      {
        "color": Colors.red,
        "start": 0.0,
        "sweep": 5 * 0.15,
      },
      // {
      //   "color": Colors.red.shade800,
      //   "start": -pi / 2,
      //   "sweep": pi / 6,
      // },
      // {
      //   "color": Colors.blue,
      //   "start": 2 * pi / 3,
      //   "sweep": pi / 6,
      // },
    ];

    for (var segment in segments) {
      paint.color = segment["color"];
      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius,
        ),
        segment["start"],
        segment["sweep"],
        false,
        paint,
      );
    }

    _drawDots(
      canvas,
      center,
      radius * 0.75,
      31,
    ); // 28 días del ciclo
  }

  void _drawDots(Canvas canvas, Offset center, double radius, int totalDots) {
    final dotPaint = Paint()..color = Colors.brown.shade400;
    for (int i = 0; i < totalDots; i++) {
      double angle = (1.82 * pi * i / totalDots) - (pi / 2);
      Offset dotOffset =
          center + Offset(radius * cos(angle), radius * sin(angle));
      canvas.drawCircle(dotOffset, 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
