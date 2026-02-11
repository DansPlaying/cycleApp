import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/theme/light.dart';

class ProfileImg extends StatelessWidget {
  final String? photoUrl;

  const ProfileImg({super.key, this.photoUrl});

  @override
  Widget build(BuildContext context) {
    final hasUrl = photoUrl != null && photoUrl!.isNotEmpty;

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
                    photoUrl!,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholder();
                    },
                  )
                : _buildPlaceholder(),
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

  Widget _buildPlaceholder() {
    return Align(
      alignment: Alignment.center,
      child: SvgPicture.asset(
        'assets/images/svg/logo-white.svg',
        width: 110.w,
      ),
    );
  }
}
