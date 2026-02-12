import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/cycle_calculator.dart';

class GraphicPeriod extends StatelessWidget {
  const GraphicPeriod({super.key});

  static const _months = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];

  String _formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}';
  }

  String _formatDateRange(DateTime start, DateTime end) {
    if (start.month == end.month) {
      return '${_months[start.month - 1]} ${start.day}-${end.day}';
    }
    return '${_months[start.month - 1]} ${start.day} - ${_months[end.month - 1]} ${end.day}';
  }

  @override
  Widget build(BuildContext context) {
    double sizeSquare = 280;
    double radius = 315 / 2;
    double effectiveRadius = radius - (40 / 2);
    double angle = 120;
    double theta = angle * (pi / 180);

    final theme = Theme.of(context);
    final now = DateTime.now();

    return BlocBuilder<CycleCubit, CycleState>(
      builder: (context, state) {
        String dateText = _formatDate(now);
        String phaseText = '';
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

          // Phase text
          switch (currentPhase) {
            case CyclePhase.menstruation:
              phaseText = 'Día $currentDay de período';
              break;
            case CyclePhase.fertile:
              phaseText = 'Ventana fértil';
              break;
            case CyclePhase.ovulation:
              phaseText = 'Día de ovulación';
              break;
            case CyclePhase.follicular:
              phaseText = 'Fase folicular';
              break;
            case CyclePhase.luteal:
              phaseText = 'Fase lútea';
              break;
            case CyclePhase.unknown:
              phaseText = 'Día $currentDay del ciclo';
              break;
          }

          // Next period prediction text
          nextPeriodText = _getNextPeriodText(state, now);
        } else {
          phaseText = 'Cargando...';
          nextPeriodText = '';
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
                          dateText,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (phaseText.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            phaseText,
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: kCustomGrey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        SizedBox(height: 8.h),
                        Text(
                          nextPeriodText,
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: kBurgundy,
                            fontWeight: FontWeight.w500,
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

  String _getNextPeriodText(CycleLoaded state, DateTime now) {
    // Currently in period
    if (state.currentPhase == CyclePhase.menstruation) {
      return 'Período en curso';
    }

    // Calculate expected date
    if (state.lastPeriodStart == null) {
      return '';
    }

    final expectedDate = state.lastPeriodStart!.add(
      Duration(days: state.averageCycleLength),
    );

    // Period might start today
    if (state.daysUntilNextPeriod == 0) {
      return 'Podría comenzar hoy';
    }

    // Period is tomorrow
    if (state.daysUntilNextPeriod == 1) {
      return 'Próximo período:\nmañana';
    }

    // Period is late
    if (state.daysUntilNextPeriod < 0) {
      final daysLate = state.daysUntilNextPeriod.abs();
      return 'Período retrasado\n$daysLate días';
    }

    // Show based on regularity
    switch (state.cycleRegularity) {
      case CycleRegularity.regular:
        return 'Próximo período:\n${_formatDate(expectedDate)}';

      case CycleRegularity.mildlyIrregular:
        // Show with ~ prefix for slight uncertainty
        return 'Próximo período:\n~${_formatDate(expectedDate)}';

      case CycleRegularity.irregular:
        // Show date range
        final buffer = (state.cycleStandardDeviation * 1.5).round().clamp(3, 7);
        final rangeStart = expectedDate.subtract(Duration(days: buffer));
        final rangeEnd = expectedDate.add(Duration(days: buffer));
        return 'Próximo período:\n${_formatDateRange(rangeStart, rangeEnd)}';

      case CycleRegularity.veryIrregular:
        // Show wider date range
        final buffer = (state.cycleStandardDeviation * 2).round().clamp(5, 14);
        final rangeStart = expectedDate.subtract(Duration(days: buffer));
        final rangeEnd = expectedDate.add(Duration(days: buffer));
        return 'Próximo período:\n${_formatDateRange(rangeStart, rangeEnd)}';

      case CycleRegularity.insufficient:
        // Show with ~ prefix and note
        return 'Próximo período:\n~${_formatDate(expectedDate)}';
    }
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
