import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/screens/home/components/graphic_period.dart';
import 'package:vitaloria/src/core/screens/home/components/week_period_status.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/widgets/custom_appbar.dart';

@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: customAppBar(
        context,
        elevation: 0,
        appBarColor: theme.scaffoldBackgroundColor,
        centerTitle: true,
        title: const Text('Tu ciclo actual'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 25.0.w),
            child: SvgPicture.asset(
              'assets/images/svg/notifications.svg',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          children: [
            SizedBox(
              height: 30.h,
            ),
            WeekPeriodStatus(),
            Padding(
              padding: EdgeInsets.only(top: 40.0.h, bottom: 60.h),
              child: GraphicPeriod(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 68.0.w),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    child: Text(
                      '¿Cómo te sientes hoy?',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    height: 28,
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: theme.elevatedButtonTheme.style!.copyWith(
                      backgroundColor: WidgetStatePropertyAll(kMustard),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        RichText(
                          textAlign: TextAlign.start,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Notamos sintomas\nextraños, ',
                                style: theme.textTheme.headlineMedium!
                                    .copyWith(color: kCustomPurple),
                              ),
                              TextSpan(
                                text: 'solicita una cita',
                                style: theme.textTheme.headlineMedium!.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: kCustomPurple,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SvgPicture.asset(
                          'assets/images/svg/carita.svg',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 100,)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
