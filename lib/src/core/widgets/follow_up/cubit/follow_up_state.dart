part of 'follow_up_cubit.dart';

abstract class FollowUpCubitState extends Equatable {
  final List<PeriodParam> periodParam;
  const FollowUpCubitState(this.periodParam);

   FollowUpCubitState copyWith({
    List<PeriodParam>? periodParam,
  });

  @override
  List<Object> get props => [periodParam];
}

final class FollowUpCubitInitial extends FollowUpCubitState {
  const FollowUpCubitInitial(super.periodParam);
  
  @override
  FollowUpCubitState copyWith({List<PeriodParam>? periodParam}) {
    return FollowUpCubitInitial(periodParam ?? this.periodParam);
  }
}


