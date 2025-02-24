import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/utils/get_current_week.dart';
import 'package:vitaloria/src/core/utils/show_custom_bottom_sheet.dart';
import 'package:vitaloria/src/core/widgets/follow_up/follow_up.dart';

class FollowUpDay extends StatelessWidget {
  const FollowUpDay({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    Future<void> showFollowUpForm() async {
      await showCustomBottomSheet(
        context: context,
        child: FollowUp(
          date: date,
        ),
        backgroundColor: kLightPink,
      );
    }

    final theme = Theme.of(context);
    String day = getDay(date);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 20.0, top: 20),
          child: GestureDetector(
            onTap: () async => await context.router.maybePop(false),
            child: Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.close,
                color: kCustomPurple,
                size: 30.w,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 30.0),
            child: RichText(
              textAlign: TextAlign.start,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Seguimiento día\n',
                    style: theme.textTheme.titleLarge!.copyWith(
                      color: kCustomPurple,
                    ),
                  ),
                  TextSpan(
                    text: day,
                    style: theme.textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kCustomPurple,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 25),
          child: Text(
            'Aún no tenemos ninguna\ninformación para mostrar',
            style: theme.textTheme.titleMedium!.copyWith(
              color: kCustomBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            await context.router.maybePop(false);
            await showFollowUpForm();
          },
          child: Text(
            'Realizar seguimiento',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
