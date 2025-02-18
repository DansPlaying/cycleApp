import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/utils/get_current_week.dart';

class GraphicPeriod extends StatelessWidget {
  const GraphicPeriod({super.key});

  @override
  Widget build(BuildContext context) {
    print(MediaQuery.of(context).size.width);
    List<String> data = getCurrentAndNextPeriod();
    double sizeSquare = 280;
    double radius = 315 / 2;
    double effectiveRadius = radius - (40 / 2);
    double angle = 120;
    double theta = angle * (pi / 180);

    final theme = Theme.of(context);
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 315,
              height: 315,
              // color: kBurgundy,
            ),
            Container(
              // color: kCustomGrey,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: sizeSquare,
                    height: sizeSquare,
                    child: CustomPaint(
                      painter: CycleProgressPainter(),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        'Hoy',
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        data[0],
                        style: theme.textTheme.titleLarge,
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        'Próximo periodo: \n${data[1]}',
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: kBurgundy,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    left: 62,
                    child: SvgPicture.asset('assets/images/svg/gota.svg',
                        height: 35),
                  ),
                ],
              ),
            ),
            Positioned(
              left: radius + effectiveRadius * cos(theta) - (30 / 2),
              top: radius + effectiveRadius * sin(theta) - (30 / 2),
              child: SvgPicture.asset(
                'assets/images/svg/fertilidad.svg',
                height: 35,
              ),
            ),
          ],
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
        "color": kCustomRed,
        "start": -pi / 2,
        "sweep": 10 * 0.15,
      },
      {
        "color": kBurgundy,
        "start": -pi / 2,
        "sweep": 7 * 0.15,
      },
      {
        "color": kBlue,
        "start": 1.3,
        "sweep": 7 * 0.15,
      },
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
    );
  }

  void _drawDots(Canvas canvas, Offset center, double radius, int totalDots) {
    for (int i = 0; i < totalDots; i++) {
      final dotPaint = Paint()
        ..color = i < DateTime.now().day ? kBurgundy : kPointGraphColor;
      double angle = (1.82 * pi * i / totalDots) - (pi / 2);
      Offset dotOffset =
          center + Offset(radius * cos(angle), radius * sin(angle));
      canvas.drawCircle(dotOffset, 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
