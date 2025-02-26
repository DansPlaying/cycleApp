import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vitaloria/src/core/depedency_injection/dependency_injection.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/utils/get_current_week.dart';
import 'package:vitaloria/src/core/widgets/follow_up/cubit/follow_up_cubit.dart';
import 'package:vitaloria/src/core/widgets/follow_up/widgets/follow_up_form.dart';

class FollowUp extends StatelessWidget {
  const FollowUp({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    String day = getDay(date);
    final theme = Theme.of(context);

    return BlocProvider<FollowUpCubit>.value(
      value: sl<FollowUpCubit>(),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 30.0, top: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 20.0),
                  child: GestureDetector(
                    onTap: () async => await context.router.maybePop(true),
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
                RichText(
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
                Expanded(
                  child: FollowUpForm(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ElevatedButton(
                onPressed: () {},
                child: Text(
                  'Guardar',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
