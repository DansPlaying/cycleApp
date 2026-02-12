import 'package:flutter/material.dart';
import 'package:cycleapp/src/core/theme/light.dart';
import 'package:cycleapp/src/core/utils/cycle_statistics.dart';
import 'package:cycleapp/src/data/models/cycle_model.dart';
import 'package:cycleapp/src/data/models/prediction_model.dart';

/// Cycle phases based on menstrual cycle
enum CyclePhase {
  menstruation, // Days 1 to periodLength (red/burgundy)
  follicular, // After period until fertile window (white)
  fertile, // 5 days before ovulation (blue)
  ovulation, // Day cycleLength - 14 (blue, special marker)
  luteal, // After ovulation until next period (skin color)
  unknown, // No data
}

/// Calculate which day of the cycle a given date falls on
/// Returns null if no period data is available
int? getCycleDay(DateTime date, DateTime? lastPeriodStart, int cycleLength) {
  if (lastPeriodStart == null) return null;

  final normalizedDate = DateTime(date.year, date.month, date.day);
  final normalizedPeriodStart = DateTime(
    lastPeriodStart.year,
    lastPeriodStart.month,
    lastPeriodStart.day,
  );

  // If date is before period start, calculate backwards
  if (normalizedDate.isBefore(normalizedPeriodStart)) {
    final daysDiff = normalizedPeriodStart.difference(normalizedDate).inDays;
    final daysIntoCurrentCycle = cycleLength - (daysDiff % cycleLength);
    return daysIntoCurrentCycle == cycleLength ? cycleLength : daysIntoCurrentCycle;
  }

  // Calculate days since last period start
  final daysDiff = normalizedDate.difference(normalizedPeriodStart).inDays;

  // Day 1 is the first day of period
  final cycleDay = (daysDiff % cycleLength) + 1;

  return cycleDay;
}

/// Get the current cycle phase for a given cycle day
CyclePhase getCyclePhase({
  required int cycleDay,
  required int cycleLength,
  required int periodLength,
}) {
  // Ovulation typically occurs 14 days before the next period
  final ovulationDay = cycleLength - 14;
  final fertileWindowStart = ovulationDay - 5;
  final fertileWindowEnd = ovulationDay + 1;

  if (cycleDay <= periodLength) {
    return CyclePhase.menstruation;
  } else if (cycleDay >= fertileWindowStart && cycleDay <= fertileWindowEnd) {
    if (cycleDay == ovulationDay) {
      return CyclePhase.ovulation;
    }
    return CyclePhase.fertile;
  } else if (cycleDay < fertileWindowStart) {
    return CyclePhase.follicular;
  } else {
    return CyclePhase.luteal;
  }
}

/// Get colors for calendar day based on cycle phase
/// Returns [backgroundColor, borderColor, textColor]
List<Color> getDayColorsFromCycle({
  required DateTime date,
  DateTime? lastPeriodStart,
  required int cycleLength,
  required int periodLength,
  List<PredictionModel>? predictions,
}) {
  final now = DateTime.now();
  final isToday = now.year == date.year &&
      now.month == date.month &&
      now.day == date.day;

  // Default colors
  Color backgroundColor = kWhiteColor;
  Color borderColor = kWhiteColor;
  Color textColor = kGreyDailyCalendarText;

  // Check predictions first (they override calculated values)
  if (predictions != null) {
    for (final prediction in predictions) {
      if (prediction.isOnDate(date)) {
        switch (prediction.type) {
          case PredictionType.period:
            backgroundColor = kBurgundy;
            textColor = kWhiteColor;
            break;
          case PredictionType.fertile:
            backgroundColor = kBlue;
            textColor = kWhiteColor;
            break;
          case PredictionType.ovulation:
            backgroundColor = kBlue;
            textColor = kWhiteColor;
            break;
        }
      }
    }
  }

  // If we have period data, calculate phase
  if (lastPeriodStart != null) {
    final cycleDay = getCycleDay(date, lastPeriodStart, cycleLength);

    if (cycleDay != null) {
      final phase = getCyclePhase(
        cycleDay: cycleDay,
        cycleLength: cycleLength,
        periodLength: periodLength,
      );

      switch (phase) {
        case CyclePhase.menstruation:
          backgroundColor = kBurgundy;
          textColor = kWhiteColor;
          break;
        case CyclePhase.fertile:
          backgroundColor = kBlue;
          textColor = kWhiteColor;
          break;
        case CyclePhase.ovulation:
          backgroundColor = kBlue;
          textColor = kWhiteColor;
          break;
        case CyclePhase.luteal:
          backgroundColor = kSkinColor;
          textColor = kWhiteColor;
          break;
        case CyclePhase.follicular:
        case CyclePhase.unknown:
          backgroundColor = kWhiteColor;
          textColor = kGreyDailyCalendarText;
          break;
      }
    }
  }

  // Override for today
  if (isToday) {
    borderColor = kBurgundy;
    if (backgroundColor == kWhiteColor) {
      textColor = kGreyDailyCalendarText;
    }
  }

  return [backgroundColor, borderColor, textColor];
}

/// Predict next period start date
DateTime predictNextPeriod({
  required DateTime lastPeriodStart,
  required int averageCycleLength,
}) {
  return lastPeriodStart.add(Duration(days: averageCycleLength));
}

/// Calculate predicted ovulation date
DateTime predictOvulation({
  required DateTime lastPeriodStart,
  required int averageCycleLength,
}) {
  // Ovulation typically occurs 14 days before the next period
  final nextPeriod = predictNextPeriod(
    lastPeriodStart: lastPeriodStart,
    averageCycleLength: averageCycleLength,
  );
  return nextPeriod.subtract(const Duration(days: 14));
}

/// Get fertile window (5 days before ovulation to 1 day after)
DateRange getFertileWindow({
  required DateTime lastPeriodStart,
  required int averageCycleLength,
}) {
  final ovulationDate = predictOvulation(
    lastPeriodStart: lastPeriodStart,
    averageCycleLength: averageCycleLength,
  );

  return DateRange(
    start: ovulationDate.subtract(const Duration(days: 5)),
    end: ovulationDate.add(const Duration(days: 1)),
  );
}

/// Calculate average cycle length from cycle history
int calculateAverageCycleLength(List<CycleModel> cycles, {int defaultLength = 28}) {
  final completedCycles = cycles.where((c) => c.cycleLength != null).toList();

  if (completedCycles.isEmpty) return defaultLength;

  final total = completedCycles.fold<int>(0, (sum, c) => sum + c.cycleLength!);
  return (total / completedCycles.length).round();
}

/// Calculate average period length from cycle history
int calculateAveragePeriodLength(List<CycleModel> cycles, {int defaultLength = 5}) {
  final completedCycles = cycles.where((c) => c.periodLength != null).toList();

  if (completedCycles.isEmpty) return defaultLength;

  final total = completedCycles.fold<int>(0, (sum, c) => sum + c.periodLength!);
  return (total / completedCycles.length).round();
}

/// Get phase description in Spanish
String getPhaseDescription(CyclePhase phase) {
  switch (phase) {
    case CyclePhase.menstruation:
      return 'Menstruación';
    case CyclePhase.follicular:
      return 'Fase folicular';
    case CyclePhase.fertile:
      return 'Ventana fértil';
    case CyclePhase.ovulation:
      return 'Ovulación';
    case CyclePhase.luteal:
      return 'Fase lútea';
    case CyclePhase.unknown:
      return 'Sin datos';
  }
}

/// Get days until next period
int getDaysUntilNextPeriod({
  required DateTime? lastPeriodStart,
  required int cycleLength,
}) {
  if (lastPeriodStart == null) return -1;

  final nextPeriod = predictNextPeriod(
    lastPeriodStart: lastPeriodStart,
    averageCycleLength: cycleLength,
  );

  final now = DateTime.now();
  final normalizedNow = DateTime(now.year, now.month, now.day);
  final normalizedNextPeriod = DateTime(
    nextPeriod.year,
    nextPeriod.month,
    nextPeriod.day,
  );

  return normalizedNextPeriod.difference(normalizedNow).inDays;
}

/// Check if a date is within a period
bool isDateInPeriod({
  required DateTime date,
  required DateTime? lastPeriodStart,
  required int cycleLength,
  required int periodLength,
}) {
  if (lastPeriodStart == null) return false;

  final cycleDay = getCycleDay(date, lastPeriodStart, cycleLength);
  if (cycleDay == null) return false;

  return cycleDay <= periodLength;
}

/// Generate predictions for future cycles (legacy - uses fixed values)
List<PredictionModel> generatePredictions({
  required String userId,
  required DateTime lastPeriodStart,
  required int cycleLength,
  required int periodLength,
  int numberOfCycles = 6,
}) {
  // Use enhanced version with empty cycle history for backwards compatibility
  return generatePredictionsEnhanced(
    userId: userId,
    lastPeriodStart: lastPeriodStart,
    cycleHistory: [],
    periodLength: periodLength,
    averageCycleLength: cycleLength,
    numberOfCycles: numberOfCycles,
  );
}

/// Generate predictions with regularity awareness and ranges
List<PredictionModel> generatePredictionsEnhanced({
  required String userId,
  required DateTime lastPeriodStart,
  required List<CycleModel> cycleHistory,
  required int periodLength,
  int? averageCycleLength,
  int numberOfCycles = 6,
}) {
  final predictions = <PredictionModel>[];

  // Calculate statistics from history
  final regularity = determineCycleRegularity(cycleHistory);

  // Use weighted average if we have history, otherwise use provided average
  final int avgCycleLength;
  if (cycleHistory.isNotEmpty && cycleHistory.any((c) => c.cycleLength != null)) {
    avgCycleLength = calculateWeightedAverageCycleLength(cycleHistory).round();
  } else {
    avgCycleLength = averageCycleLength ?? 28;
  }

  var currentPeriodStart = lastPeriodStart;

  for (var i = 0; i < numberOfCycles; i++) {
    final cyclesAhead = i + 1;

    // Calculate expected period start
    final expectedPeriodStart = currentPeriodStart.add(
      Duration(days: avgCycleLength),
    );

    // Calculate confidence
    final confidence = calculatePredictionConfidence(
      cycles: cycleHistory,
      regularity: regularity,
      cyclesAhead: cyclesAhead,
    );

    // Period prediction
    predictions.add(PredictionModel.periodPrediction(
      oderId: userId,
      startDate: expectedPeriodStart,
      periodLength: periodLength,
      confidence: confidence,
    ));

    // Ovulation prediction (14 days before expected period)
    final expectedOvulation = expectedPeriodStart.subtract(
      const Duration(days: 14),
    );

    predictions.add(PredictionModel.ovulationPrediction(
      oderId: userId,
      ovulationDate: expectedOvulation,
      confidence: (confidence * 0.85).round(),
    ));

    // Fertile window - expand based on regularity
    final ovulationBuffer = getOvulationRangeBuffer(regularity);
    final fertileStart = expectedOvulation.subtract(
      Duration(days: 5 + ovulationBuffer),
    );
    final fertileEnd = expectedOvulation.add(
      Duration(days: 1 + ovulationBuffer),
    );

    predictions.add(PredictionModel(
      id: '',
      oderId: userId,
      type: PredictionType.fertile,
      predictedRange: DateRange(start: fertileStart, end: fertileEnd),
      calculatedAt: DateTime.now(),
      confidence: (confidence * 0.8).round(),
    ));

    currentPeriodStart = expectedPeriodStart;
  }

  return predictions;
}
