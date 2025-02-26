import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vitaloria/src/core/blocs/bottom_bar_navigation_bloc/bottom_bar_navigation_cubit.dart';
import 'package:vitaloria/src/core/depedency_injection/dependency_injection.dart';
import 'package:vitaloria/src/core/router/router.gr.dart';
import 'package:vitaloria/src/core/widgets/bottom_nav_bar/my_custom_bottom_nav_bar.dart';

@RoutePage()
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NavigationCubit>.value(
      value: sl<NavigationCubit>(),
      child: AutoTabsRouter(
        routes: const [
          HomeRoute(),
          CalendarRoute(),
          FollowUpRoute(),
          ExploreRoute(),
          ProfileRoute(),
        ],
        transitionBuilder: (context, child, animation) => AnimatedSwitcher(
          duration: const Duration(milliseconds: 1000),
          switchInCurve: Curves.easeOut,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        ),
        builder: (context, child) {
          final NavigationCubit navCubit = BlocProvider.of<NavigationCubit>(context);
          return BlocListener<NavigationCubit, NavigationState>(
            listener: (context, state) {
              int index = 0;
              if(state.currentBottomNavigationIndex == 2){
                index = 1;
                navCubit.setBottomNavigationIndex(1);
                
              }else{
                index = state.currentBottomNavigationIndex;
              }

              AutoTabsRouter.of(context)
                  .setActiveIndex(index);
            },
            child: BlocBuilder<NavigationCubit, NavigationState>(
              builder: (context, state) {
                return Scaffold(
                  extendBody: true,
                  bottomNavigationBar: const MyCustomBottomNavBar(),
                  body: child,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
