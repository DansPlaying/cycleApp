import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/screens/profile/components/custom_inputs.dart';
import 'package:vitaloria/src/core/screens/profile/components/custom_row_text.dart';
import 'package:vitaloria/src/core/screens/profile/components/footer_page.dart';
import 'package:vitaloria/src/core/screens/profile/components/profile_img.dart';
import 'package:vitaloria/src/core/widgets/custom_appbar.dart';

@RoutePage()
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FocusNode _focusName = FocusNode();
  final FocusNode _focusEmail = FocusNode();
  final TextEditingController _nameController =
      TextEditingController(text: 'María Camila Roballo');
  final TextEditingController _emailController =
      TextEditingController(text: 'camila@gmail.com');
  bool _isFocusName = false;
  bool _isFocusEmail = false;

  @override
  void initState() {
    super.initState();

    _focusName.addListener(() {
      setState(() {
        _isFocusName = _focusName.hasFocus;
      });
    });

    _focusEmail.addListener(() {
      setState(() {
        _isFocusEmail = _focusEmail.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusName.dispose();
    _focusEmail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: customAppBar(
          context,
          centerTitle: true,
          title: const Text('Perfil'),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 25.0.w),
              child: SvgPicture.asset(
                'assets/images/svg/notifications.svg',
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            SvgPicture.asset(
              alignment: Alignment.center,
              width: double.infinity,
              height: double.infinity,
              'assets/images/svg/background.svg',
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: ListView(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 60.h, bottom: 30.h),
                    child: SvgPicture.asset(
                      'assets/images/svg/logo.svg',
                      width: 171.w,
                    ),
                  ),
                  ProfileImg(),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 50.w, vertical: 30.h),
                    child: Column(
                      children: [
                        CustomInputsProfile(
                          title: 'Nombre completo',
                          controller: _nameController,
                          svgRoute: 'assets/images/svg/person.svg',
                          hasFocus: _isFocusName,
                          focusNode: _focusName,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: CustomInputsProfile(
                            title: 'Correo electrónico',
                            controller: _emailController,
                            svgRoute: 'assets/images/svg/message.svg',
                            hasFocus: _isFocusEmail,
                            focusNode: _focusEmail,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 80.w),
                    child: Column(
                      children: [
                        CustomRowText(text: 'Soporte'),
                        SizedBox(
                          height: 10,
                        ),
                        CustomRowText(text: 'Legal'),
                      ],
                    ),
                  ),
                  FooterPage()
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
