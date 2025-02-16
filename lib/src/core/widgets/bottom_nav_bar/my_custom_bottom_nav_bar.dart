import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vitaloria/src/core/widgets/bottom_nav_bar/components/nav_bar_item.dart';

import '../../blocs/bottom_bar_navigation_bloc/bottom_bar_navigation_cubit.dart';

class NavBarElements {
  final String assetRoute;
  final String text;

  const NavBarElements({
    required this.assetRoute,
    required this.text,
  });
}

class MyCustomBottomNavBar extends StatelessWidget {

  const MyCustomBottomNavBar({
    super.key,
  });

  final List<NavBarElements> navBarElements = const [
    NavBarElements(assetRoute: 'assets/images/svg/water-drop.svg', text: 'Hoy'),
    NavBarElements(assetRoute: 'assets/images/svg/calendar.svg', text: 'Calendario'),
    NavBarElements(assetRoute: 'assets/images/svg/plus.svg', text: 'Seguimiento'),
    NavBarElements(assetRoute: 'assets/images/svg/explore.svg', text: 'Explorar'),
    NavBarElements(assetRoute: 'assets/images/svg/person.svg', text: 'Perfil')
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final NavigationCubit navCubit = BlocProvider.of<NavigationCubit>(context);

    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, state) {
        final selectedIndex = state.currentBottomNavigationIndex;
        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: Color.fromARGB(192, 248, 248, 248),
            ),
            height: 110.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Column(
                children: [
                  Container(height: 1.5, color: theme.disabledColor,),
                  SizedBox(height: 20.h,),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: navBarElements.map(
                        (assetSvg) {
                          int index = navBarElements.indexOf(assetSvg);
                    
                          return GestureDetector(
                            onTap: () => navCubit.setBottomNavigationIndex(index),
                            child: NavBarItem(
                              assetSvg: navBarElements[index].assetRoute,
                              text: navBarElements[index].text,
                              isSelected: index == selectedIndex,
                            ),
                          );
                        },
                      ).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
