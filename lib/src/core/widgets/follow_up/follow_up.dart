import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/utils/get_current_week.dart';

class FollowUp extends StatelessWidget {
  const FollowUp({super.key});

  @override
  Widget build(BuildContext context) {
    String today = getCurrentDay();
    final theme = Theme.of(context);

    return Stack(
      children: [
        ListView(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.close,
                color: kCustomPurple,
                size: 24.w,
              ),
            ),
            RichText(
              textAlign: TextAlign.start,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Seguimiento día\n',
                    style: theme.textTheme.headlineMedium!.copyWith(
                      color: kCustomPurple,
                    ),
                  ),
                  TextSpan(
                    text: today,
                    style: theme.textTheme.headlineMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kCustomPurple,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ElevatedButton(
          onPressed: () {},
          child: Text(
            'Guardar',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
