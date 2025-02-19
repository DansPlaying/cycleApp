part of 'bottom_bar_navigation_cubit.dart';

class NavigationState extends Equatable {
  const NavigationState(this.currentBottomNavigationIndex);
  final int currentBottomNavigationIndex;

  @override
  List<Object> get props => [currentBottomNavigationIndex];

  NavigationState newBottomNavigationIndex(int index) {
    return NavigationState(index);
  }
}

class InitialNavigation extends NavigationState {
  const InitialNavigation(int? initialBottomNavigationIndex)
      : super(initialBottomNavigationIndex ?? 0);
}
