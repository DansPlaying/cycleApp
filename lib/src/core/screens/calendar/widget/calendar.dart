import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cycleapp/src/core/blocs/cycle_cubit/cycle_cubit.dart';
import 'package:cycleapp/src/core/screens/calendar/widget/follow_up_day.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/get_calendar_data.dart';
import 'package:cycleapp/src/core/utils/get_current_week.dart';
import 'package:cycleapp/src/core/utils/show_custom_bottom_sheet.dart';

class CustomCalendar extends StatefulWidget {
  const CustomCalendar({super.key});

  @override
  CustomCalendarState createState() => CustomCalendarState();
}

class CustomCalendarState extends State<CustomCalendar> {
  List<DateTime> months = generateMonths();
  final ScrollController _controller = ScrollController();
  final int initialIndex = 2;
  final double itemHeight = 430.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.jumpTo(initialIndex * itemHeight);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CycleCubit, CycleState>(
      builder: (context, cycleState) {
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _controller,
                padding: const EdgeInsets.symmetric(vertical: 10),
                itemCount: months.length,
                itemBuilder: (context, index) {
                  return buildMonthView(months[index], cycleState);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildMonthView(DateTime date, CycleState cycleState) {
    final theme = Theme.of(context);
    List<Widget> dayWidgets = [];

    DateTime firstDay = DateTime(date.year, date.month, 1);
    int daysInMonth = DateTime(date.year, date.month + 1, 0).day;
    int startWeekday = (firstDay.weekday - 1) % 7;

    for (int i = 0; i < startWeekday; i++) {
      dayWidgets.add(Container());
    }

    for (int i = 1; i <= daysInMonth; i++) {
      dayWidgets.add(buildDayItem(DateTime(date.year, date.month, i), cycleState));
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 40.0),
      child: Container(
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(60),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0, top: 15),
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  parsedMonth(date),
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: kCustomBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ["Lun", "Mar", "Mie", "Jue", "Vie", "Sab", "Dom"]
                  .map((day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: theme.textTheme.titleSmall!
                                .copyWith(color: kCustomBlack),
                          ),
                        ),
                      ))
                  .toList(),
            ),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: dayWidgets,
            ),
            const SizedBox(
              height: 15,
            )
          ],
        ),
      ),
    );
  }

  Widget buildDayItem(DateTime date, CycleState cycleState) {
    final theme = Theme.of(context);
    final colors = _getDayColors(date, cycleState);
    return GestureDetector(
      onTap: () async {
        await showCustomBottomSheet(
          context: context,
          child: FollowUpDay(
            date: date,
          ),
          backgroundColor: kLightPink,
        );
      },
      child: Container(
        margin: const EdgeInsets.all(7),
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors[0],
            border: Border.all(
              width: 2,
              color: colors[1],
            )),
        child: Center(
          child: Text(
            "${date.day}",
            style: theme.textTheme.titleSmall!.copyWith(
              color: colors[2],
            ),
          ),
        ),
      ),
    );
  }

  List<Color> _getDayColors(DateTime date, CycleState cycleState) {
    // If cycle data is loaded, use it
    if (cycleState is CycleLoaded) {
      final colors = context.read<CycleCubit>().getDayColors(date);
      return colors.cast<Color>();
    }

    // Fallback to basic today highlighting
    var now = DateTime.now();
    bool isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;

    Color backgroundColor = kWhiteColor;
    Color borderColor = isToday ? kBurgundy : kWhiteColor;
    Color textColor = kGreyDailyCalendarText;

    return [backgroundColor, borderColor, textColor];
  }
}
