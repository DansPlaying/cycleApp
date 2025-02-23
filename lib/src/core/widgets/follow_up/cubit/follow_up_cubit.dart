import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:vitaloria/src/core/widgets/follow_up/data/follow_up_structure.dart';

part 'follow_up_state.dart';

class FollowUpCubit extends Cubit<FollowUpCubitState> {
  FollowUpCubit() : super(FollowUpCubitInitial(followUpStructure));

  void updateSelection(
      bool uniqueSelection, int indexCategory, int indexSelection) {
    final updatedParams = List<PeriodParam>.from(state.periodParam);
    final category = updatedParams[indexCategory];
    var updatedSymptoms = List<Symptoms>.from(category.symptoms);

    if (uniqueSelection) {
      updatedSymptoms = updatedSymptoms.map((symptom) {
        return symptom.copyWith(isSelected: false);
      }).toList();
    }

    updatedSymptoms[indexSelection] = updatedSymptoms[indexSelection].copyWith(
      isSelected: !updatedSymptoms[indexSelection].isSelected,
    );

    updatedParams[indexCategory] = category.copyWith(symptoms: updatedSymptoms);

    emit(state.copyWith(periodParam: updatedParams));
  }
}
