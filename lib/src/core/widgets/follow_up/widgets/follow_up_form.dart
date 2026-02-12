import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/widgets/follow_up/cubit/follow_up_cubit.dart';

class FollowUpForm extends StatefulWidget {
  const FollowUpForm({super.key});

  @override
  State<FollowUpForm> createState() => _FollowUpFormState();
}

class _FollowUpFormState extends State<FollowUpForm> {
  void _showInfoDialog(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title.replaceAll(':', '')),
        content: SingleChildScrollView(
          child: Text(
            description.isEmpty ? 'Información no disponible.' : description,
            style: TextStyle(
              fontSize: 14.sp,
              color: kCustomBlack,
              height: 1.5,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cerrar',
              style: TextStyle(color: kPink),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FollowUpCubit, FollowUpCubitState>(
      builder: (context, state) {
        final cubit = BlocProvider.of<FollowUpCubit>(context);
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.only(top: 15,),
          child: ListView(
            children: state.periodParam.asMap().entries.map((entry) {
              final int paramIndex = entry.key;
              final param = entry.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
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
                      GestureDetector(
                        onTap: () => _showInfoDialog(context, param.name, param.description),
                        child: Text(
                          'Leer más >',
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: kBlue,
                          ),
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
                      children: param.symptoms.asMap().entries.map((entry) {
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
                            padding: EdgeInsets.only(right: 30.0),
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
                                    borderRadius: BorderRadius.circular(
                                      15.r,
                                    ),
                                    border: Border.all(
                                      color: symptom.isSelected
                                          ? kPink
                                          : kLightPink,
                                      width: 2,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: symptom.img.contains('.png')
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
                                  style: theme.textTheme.labelLarge!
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
                    height: state.periodParam.length - 1 == paramIndex ? 100 : 25,
                  )
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
