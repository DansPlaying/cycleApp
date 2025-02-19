import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'bottom_bar_navigation_state.dart';

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(const InitialNavigation(0));

  void setBottomNavigationIndex(int newIndex) {
    emit(state.newBottomNavigationIndex(newIndex));
  }
}
