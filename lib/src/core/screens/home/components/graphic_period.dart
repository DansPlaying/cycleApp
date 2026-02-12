import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/cycle_calculator.dart';
import 'package:cycleapp/src/core/utils/cycle_statistics.dart';
import 'package:cycleapp/src/core/utils/get_current_week.dart';

class GraphicPeriod extends StatelessWidget {
  const GraphicPeriod({super.key});

  @override
  Widget build(BuildContext context) {
    double sizeSquare = 280;
    double radius = 315 / 2;
    double effectiveRadius = radius - (40 / 2);
    double angle = 120;
    double theta = angle * (pi / 180);

    final theme = Theme.of(context);

    return BlocBuilder<CycleCubit, CycleState>(
      builder: (context, state) {
        String todayText = '';
        String nextPeriodText = '';
        int currentDay = 0;
        int cycleLength = 28;
        int periodLength = 5;
        CyclePhase currentPhase = CyclePhase.unknown;

        if (state is CycleLoaded) {
          currentDay = state.currentCycleDay ?? 0;
          cycleLength = state.averageCycleLength;
          periodLength = state.averagePeriodLength;
          currentPhase = state.currentPhase;

          switch (currentPhase) {
            case CyclePhase.menstruation:
              todayText = 'Día $currentDay de período';
              break;
            case CyclePhase.fertile:
              todayText = 'Ventana fértil';
              break;
            case CyclePhase.ovulation:
              todayText = 'Día de ovulación';
              break;
            case CyclePhase.follicular:
              todayText = 'Fase folicular';
              break;
            case CyclePhase.luteal:
              todayText = 'Fase lútea';
              break;
            case CyclePhase.unknown:
              todayText = 'Sin datos';
              break;
          }

          if (state.daysUntilNextPeriod > 0) {
            if (state.daysUntilNextPeriod == 1) {
              nextPeriodText = 'Próximo período: mañana';
            } else {
              // For irregular cycles, show a range
              if (state.cycleRegularity == CycleRegularity.irregular ||
                  state.cycleRegularity == CycleRegularity.veryIrregular) {
                final buffer = getOvulationRangeBuffer(state.cycleRegularity);
                final minDays = (state.daysUntilNextPeriod - buffer).clamp(1, 99);
                final maxDays = state.daysUntilNextPeriod + buffer;
                nextPeriodText = 'Próximo período:\nen $minDays-$maxDays días';
              } else {
                nextPeriodText = 'Próximo período:\nen ${state.daysUntilNextPeriod} días';
              }
            }
          } else if (state.daysUntilNextPeriod == 0) {
            nextPeriodText = 'Tu período podría comenzar hoy';
          } else if (currentPhase == CyclePhase.menstruation) {
            nextPeriodText = 'Período en curso';
          } else {
            final data = getCurrentAndNextPeriod();
            nextPeriodText = 'Próximo período:\n${data[1]}';
          }
        } else {
          final data = getCurrentAndNextPeriod();
          todayText = data[0];
          nextPeriodText = 'Próximo período:\n${data[1]}';
        }

        return Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(
                  width: 315,
                  height: 315,
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: sizeSquare,
                      height: sizeSquare,
                      child: CustomPaint(
                        painter: CycleProgressPainter(
                          currentDay: currentDay,
                          cycleLength: cycleLength,
                          periodLength: periodLength,
                          currentPhase: currentPhase,
                        ),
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
                          todayText,
                          style: theme.textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Text(
                          nextPeriodText,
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
      },
    );
  }
}

class CycleProgressPainter extends CustomPainter {
  final int currentDay;
  final int cycleLength;
  final int periodLength;
  final CyclePhase currentPhase;

  CycleProgressPainter({
    required this.currentDay,
    required this.cycleLength,
    required this.periodLength,
    required this.currentPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 40;

    final totalAngle = 2 * pi * 0.86;
    final startAngle = -pi / 2;

    final periodSweep = (periodLength / cycleLength) * totalAngle;

    final ovulationDay = cycleLength - 14;
    final fertileStart = ovulationDay - 5;
    final fertileEnd = ovulationDay + 1;

    final fertileStartAngle = startAngle + ((fertileStart - 1) / cycleLength) * totalAngle;
    final fertileSweep = ((fertileEnd - fertileStart + 1) / cycleLength) * totalAngle;

    paint.color = Colors.grey.shade300;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalAngle,
      false,
      paint,
    );

    paint.color = kBurgundy;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      periodSweep * 0.7,
      false,
      paint,
    );

    paint.color = kCustomRed;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      periodSweep,
      false,
      paint,
    );

    paint.color = kBlue;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      fertileStartAngle,
      fertileSweep,
      false,
      paint,
    );

    _drawDots(
      canvas,
      center,
      radius * 0.75,
      cycleLength,
      currentDay,
    );
  }

  void _drawDots(Canvas canvas, Offset center, double radius, int totalDots, int currentDot) {
    for (int i = 0; i < totalDots; i++) {
      final dotPaint = Paint()
        ..color = i < currentDot ? kBurgundy : kPointGraphColor;
      double angle = (1.82 * pi * i / totalDots) - (pi / 2);
      Offset dotOffset =
          center + Offset(radius * cos(angle), radius * sin(angle));
      canvas.drawCircle(dotOffset, 2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(CycleProgressPainter oldDelegate) =>
      oldDelegate.currentDay != currentDay ||
      oldDelegate.cycleLength != cycleLength ||
      oldDelegate.periodLength != periodLength ||
      oldDelegate.currentPhase != currentPhase;
}
