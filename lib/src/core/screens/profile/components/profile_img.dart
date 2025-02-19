import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/theme/light.dart';

class ProfileImg extends StatelessWidget {
  final hasUrl = true;
  const ProfileImg({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 225.w,
      width: 225.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 187.w,
            height: 187.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(
                Radius.circular(30.r),
              ),
              color: kBgImgGrey,
            ),
            clipBehavior: Clip.hardEdge,
            child: hasUrl
                ? Image.network(
                    'https://st4.depositphotos.com/12982378/30958/i/450/depositphotos_309582382-stock-photo-attractive-young-woman-white-shirt.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.error,
                        size: 50,
                        color: Colors.red,
                      );
                    },
                  )
                : Align(
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      'assets/images/svg/logo-white.svg',
                      width: 110.w,
                    ),
                  ),
          ),
          Positioned(
            bottom: 0,
            child: SvgPicture.asset(
              height: 40.w,
              width: 40.w,
              'assets/images/svg/camera-img.svg',
            ),
          ),
        ],
      ),
    );
  }
}
