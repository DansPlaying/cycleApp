import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/cycle_calculator.dart';
import 'package:cycleapp/src/core/utils/get_current_week.dart';

class WeekPeriodStatus extends StatelessWidget {
  const WeekPeriodStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysData = getCurrentWeekDays();

    return BlocBuilder<CycleCubit, CycleState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: theme.colorScheme.primary,
                width: 1,
              ),
            ),
            height: 93,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: daysData.asMap().entries.map(
                (entry) {
                  final index = entry.key;
                  final day = entry.value;

                  final now = DateTime.now();
                  final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
                  final dayDate = startOfWeek.add(Duration(days: index));

                  Color dayColor = _getDayColor(dayDate, state);

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        day.name[0].toUpperCase() + day.name.substring(1),
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: kCustomGrey,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dayColor,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            day.number,
                            style: theme.textTheme.titleSmall!.copyWith(
                                color: kWhiteColor
                            ),
                          ),
                        ),
                      )
                    ],
                  );
                },
              ).toList(),
            ),
          ),
        );
      },
    );
  }

  Color _getDayColor(DateTime date, CycleState state) {
    // No data available - show neutral gray
    if (state is! CycleLoaded || state.lastPeriodStart == null) {
      return kLightGrey;
    }

    final cycleDay = getCycleDay(
      date,
      state.lastPeriodStart,
      state.averageCycleLength,
    );

    if (cycleDay == null) {
      return kLightGrey;
    }

    final phase = getCyclePhase(
      cycleDay: cycleDay,
      cycleLength: state.averageCycleLength,
      periodLength: state.averagePeriodLength,
    );

    switch (phase) {
      case CyclePhase.menstruation:
        return kBurgundy;
      case CyclePhase.fertile:
      case CyclePhase.ovulation:
        return kBlue;
      case CyclePhase.luteal:
        return kSkinColor;
      case CyclePhase.follicular:
        return kPink;
      case CyclePhase.unknown:
        return kLightGrey;
    }
  }
}
