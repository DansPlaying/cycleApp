import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/utils/get_current_week.dart';

class WeekPeriodStatus extends StatelessWidget {
  const WeekPeriodStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysData = getCurrentWeekDays();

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
          children: daysData.map(
            (day) {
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
                  SizedBox(height: 5,),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: day.name == 'lun' ? kSkinColor : kBurgundy,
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
  }
}
