import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FooterPage extends StatelessWidget {
  const FooterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 40.0.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/images/svg/facebook.svg',
              ),
              SizedBox(
                width: 30,
              ),
              SvgPicture.asset(
                'assets/images/svg/instagram.svg',
              ),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: () {},
          child: Text(
            'Guardar',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        SizedBox(
          height: 80,
        )
      ],
    );
  }
}
