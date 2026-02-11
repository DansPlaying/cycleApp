import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:cycleapp/src/core/widgets/follow_up/data/follow_up_structure.dart';
import 'package:cycleapp/src/data/models/daily_log_model.dart';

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

  /// Reset the cubit to initial state
  void reset() {
    emit(FollowUpCubitInitial(followUpStructure));
  }

  /// Load existing daily log data
  void loadFromDailyLog(DailyLogModel log) {
    final updatedParams = List<PeriodParam>.from(followUpStructure);

    // Map DailyLogModel fields back to UI state
    // This is a simplified mapping - in production, you'd want to match exact symptom names

    emit(state.copyWith(periodParam: updatedParams));
  }

  /// Convert current state to DailyLogModel
  DailyLogModel toDailyLogModel({
    required String userId,
    required DateTime date,
  }) {
    final params = state.periodParam;

    // Extract selections from each category
    FlowIntensity? flowIntensity;
    SpottingColor? spotting;
    EnergyLevel? energy;
    bool hasPMS = false;
    CervicalMucus? cervicalMucus;
    StoolCondition? stool;
    WorkLimitation? workLimitation;
    SociabilityLevel? sociability;
    PhysicalActivityLimitation? physicalActivity;
    List<String> feelings = [];
    List<String> pains = [];
    List<String> sexualLife = [];
    List<String> digestion = [];

    for (int i = 0; i < params.length; i++) {
      final category = params[i];
      final selectedSymptoms = category.symptoms
          .where((s) => s.isSelected)
          .map((s) => s.name)
          .toList();

      switch (i) {
        case 0: // Período
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected == 'Ligero') {
              flowIntensity = FlowIntensity.light;
            } else if (selected == 'Moderado') {
              flowIntensity = FlowIntensity.moderate;
            } else if (selected == 'Fuerte') {
              flowIntensity = FlowIntensity.heavy;
            } else if (selected == 'Intenso') {
              flowIntensity = FlowIntensity.intense;
            }
          }
          break;
        case 1: // Manchado
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected == 'Rojo') {
              spotting = SpottingColor.red;
            } else if (selected == 'Marrón') {
              spotting = SpottingColor.brown;
            }
          }
          break;
        case 2: // Sentimiento (multi-select)
          feelings = selectedSymptoms;
          break;
        case 3: // Dolor (multi-select)
          pains = selectedSymptoms;
          break;
        case 4: // Vida sexual (multi-select)
          sexualLife = selectedSymptoms;
          break;
        case 5: // Energía
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected == 'OK') {
              energy = EnergyLevel.ok;
            } else if (selected == 'Agotamiento') {
              energy = EnergyLevel.exhausted;
            } else if (selected == 'Cansancio') {
              energy = EnergyLevel.tired;
            } else if (selected == 'Vitalidad') {
              energy = EnergyLevel.vital;
            } else if (selected.contains('Alto')) {
              energy = EnergyLevel.highPerformance;
            }
          }
          break;
        case 6: // SPM
          hasPMS = selectedSymptoms.isNotEmpty;
          break;
        case 7: // Secreciones
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected == 'Ninguna') {
              cervicalMucus = CervicalMucus.none;
            } else if (selected == 'Pegajosa') {
              cervicalMucus = CervicalMucus.sticky;
            } else if (selected == 'Cremosa') {
              cervicalMucus = CervicalMucus.creamy;
            } else if (selected.contains('Clara')) {
              cervicalMucus = CervicalMucus.eggWhite;
            } else if (selected == 'Atípica') {
              cervicalMucus = CervicalMucus.atypical;
            }
          }
          break;
        case 8: // Digestión (multi-select)
          digestion = selectedSymptoms;
          break;
        case 9: // Heces
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected == 'Ok') {
              stool = StoolCondition.ok;
            } else if (selected == 'Estreñimiento') {
              stool = StoolCondition.constipation;
            } else if (selected == 'Diarrea') {
              stool = StoolCondition.diarrhea;
            }
          }
          break;
        case 10: // Actividad Laboral
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected.contains('Sin')) {
              workLimitation = WorkLimitation.none;
            } else if (selected == 'Leve') {
              workLimitation = WorkLimitation.mild;
            } else if (selected == 'Moderada') {
              workLimitation = WorkLimitation.moderate;
            } else if (selected == 'Severa') {
              workLimitation = WorkLimitation.severe;
            } else if (selected.contains('Incapacidad')) {
              workLimitation = WorkLimitation.totalIncapacity;
            }
          }
          break;
        case 11: // Sociabilidad
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected == 'Normal') {
              sociability = SociabilityLevel.normal;
            } else if (selected.contains('esfuerzo')) {
              sociability = SociabilityLevel.withEffort;
            } else if (selected.contains('aislar')) {
              sociability = SociabilityLevel.tendencyToIsolate;
            }
          }
          break;
        case 12: // Actividad Física
          if (selectedSymptoms.isNotEmpty) {
            final selected = selectedSymptoms.first;
            if (selected.contains('Sin')) {
              physicalActivity = PhysicalActivityLimitation.none;
            } else if (selected == 'Leve') {
              physicalActivity = PhysicalActivityLimitation.mild;
            } else if (selected == 'Moderada') {
              physicalActivity = PhysicalActivityLimitation.moderate;
            } else if (selected == 'Severa') {
              physicalActivity = PhysicalActivityLimitation.severe;
            } else if (selected.contains('Incapacidad')) {
              physicalActivity = PhysicalActivityLimitation.totalIncapacity;
            }
          }
          break;
      }
    }

    return DailyLogModel(
      id: '',
      oderId: userId,
      date: date,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      flowIntensity: flowIntensity,
      spotting: spotting,
      energy: energy,
      hasPMS: hasPMS,
      cervicalMucus: cervicalMucus,
      stool: stool,
      workLimitation: workLimitation,
      sociability: sociability,
      physicalActivity: physicalActivity,
      feelings: feelings,
      pains: pains,
      sexualLife: sexualLife,
      digestion: digestion,
    );
  }
}
