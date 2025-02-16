import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/widgets/custom_appbar.dart';

@RoutePage()
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(context,
          title: const Text('Perfil'),
          centerTitle: true,
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 25.0.w),
              child: SvgPicture.asset(
                'assets/images/svg/notifications.svg',
              ),
            ),
          ]),
      body: Stack(
        children: [
          SvgPicture.asset(
            alignment: Alignment.topRight,
            width: double.infinity,
            height: double.infinity,
            'assets/images/svg/background.svg',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Container(
              child: Text('HOLa'),
            ),
          ),
        ],
      ),
    );
  }
}
