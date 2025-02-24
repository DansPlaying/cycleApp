import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/depedency_injection/dependency_injection.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/utils/get_current_week.dart';
import 'package:vitaloria/src/core/widgets/follow_up/cubit/follow_up_cubit.dart';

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
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 20.0),
                        child: GestureDetector(
                          onTap: () async =>
                              await context.router.maybePop(true),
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
                      BlocBuilder<FollowUpCubit, FollowUpCubitState>(
                        builder: (context, state) {
                          final cubit = BlocProvider.of<FollowUpCubit>(context);
                          final theme = Theme.of(context);
                          return Padding(
                            padding: const EdgeInsets.only(top: 15),
                            child: Column(
                              children: state.periodParam
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final int paramIndex = entry.key;
                                final param = entry.value;
                                return Column(
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          param.name,
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        SizedBox(
                                          width: 20.w,
                                        ),
                                        Text(
                                          'Leer más >',
                                          style: theme.textTheme.labelMedium!
                                              .copyWith(
                                            color: kBlue,
                                          ),
                                        )
                                      ],
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    SizedBox(
                                      height: 123,
                                      child: ListView(
                                        scrollDirection: Axis.horizontal,
                                        children: param.symptoms
                                            .asMap()
                                            .entries
                                            .map((entry) {
                                          final int symptomIndex = entry.key;
                                          final symptom = entry.value;
                                          return GestureDetector(
                                            onTap: () {
                                              cubit.updateSelection(
                                                !param.multipleSelection,
                                                paramIndex,
                                                symptomIndex,
                                              );
                                            },
                                            child: Padding(
                                              padding:
                                                  EdgeInsets.only(right: 30.0),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    height: 76,
                                                    width: 76,
                                                    decoration: BoxDecoration(
                                                      color: symptom.isSelected
                                                          ? kPinkSelection
                                                          : kWhiteColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        15.r,
                                                      ),
                                                      border: Border.all(
                                                        color:
                                                            symptom.isSelected
                                                                ? kPink
                                                                : kWhiteColor,
                                                        width: 2,
                                                      ),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              18),
                                                      child: symptom.img
                                                              .contains('.png')
                                                          ? Image.asset(
                                                              'assets/images/png/${symptom.img}')
                                                          : SvgPicture.asset(
                                                              'assets/images/svg/${symptom.img}',
                                                            ),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 10,
                                                  ),
                                                  Text(
                                                    symptom.name,
                                                    textAlign: TextAlign.center,
                                                    style: theme
                                                        .textTheme.labelLarge!
                                                        .copyWith(height: 1.3),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 25,
                                    )
                                  ],
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
                      SizedBox(
                        height: 100,
                      )
                    ],
                  ),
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
