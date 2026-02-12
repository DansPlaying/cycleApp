import 'dart:math';

import 'package:cycleapp/src/data/models/cycle_model.dart';

/// Cycle regularity classification based on Coefficient of Variation (CV)
enum CycleRegularity {
  regular,          // CV < 10%: Very predictable
  mildlyIrregular,  // CV 10-20%: Somewhat predictable
  irregular,        // CV 20-40%: Less predictable
  veryIrregular,    // CV > 40%: Highly unpredictable
  insufficient,     // < 3 cycles recorded
}

/// Calculate standard deviation of cycle lengths
double calculateCycleStandardDeviation(List<CycleModel> cycles) {
  if (cycles.length < 2) return 0;

  final lengths = cycles
      .where((c) => c.cycleLength != null)
      .map((c) => c.cycleLength!.toDouble())
      .toList();

  if (lengths.length < 2) return 0;

  final mean = lengths.reduce((a, b) => a + b) / lengths.length;
  final squaredDiffs = lengths.map((x) => pow(x - mean, 2));
  final variance = squaredDiffs.reduce((a, b) => a + b) / lengths.length;

  return sqrt(variance);
}

/// Calculate coefficient of variation (CV) - key metric for regularity
/// CV = (standard deviation / mean) * 100
double calculateCycleCV(List<CycleModel> cycles) {
  if (cycles.isEmpty) return 0;

  final lengths = cycles
      .where((c) => c.cycleLength != null)
      .map((c) => c.cycleLength!)
      .toList();

  if (lengths.isEmpty) return 0;

  final avg = lengths.reduce((a, b) => a + b) / lengths.length;
  final stdDev = calculateCycleStandardDeviation(cycles);

  if (avg == 0) return 0;
  return (stdDev / avg) * 100;
}

/// Determine cycle regularity classification
CycleRegularity determineCycleRegularity(List<CycleModel> cycles) {
  final completedCycles = cycles.where((c) => c.cycleLength != null).toList();

  if (completedCycles.length < 3) return CycleRegularity.insufficient;

  final cv = calculateCycleCV(completedCycles);

  if (cv < 10) return CycleRegularity.regular;
  if (cv < 20) return CycleRegularity.mildlyIrregular;
  if (cv < 40) return CycleRegularity.irregular;
  return CycleRegularity.veryIrregular;
}

/// Get cycle length range (min, max)
(int, int) getCycleLengthRange(List<CycleModel> cycles) {
  final lengths = cycles
      .where((c) => c.cycleLength != null)
      .map((c) => c.cycleLength!)
      .toList();

  if (lengths.isEmpty) return (28, 28);

  return (lengths.reduce(min), lengths.reduce(max));
}

/// Calculate weighted average cycle length (recent cycles weighted more)
double calculateWeightedAverageCycleLength(List<CycleModel> cycles) {
  if (cycles.isEmpty) return 28.0;

  final completedCycles = cycles.where((c) => c.cycleLength != null).toList();
  if (completedCycles.isEmpty) return 28.0;

  // Sort by date (most recent first)
  completedCycles.sort((a, b) => b.periodStartDate.compareTo(a.periodStartDate));

  // Take last 6 cycles max for calculation
  final recentCycles = completedCycles.take(6).toList();

  // Weights: most recent = highest weight
  final weights = <double>[1.0, 0.8, 0.6, 0.5, 0.4, 0.3];

  double weightedSum = 0;
  double totalWeight = 0;

  for (int i = 0; i < recentCycles.length; i++) {
    final weight = weights[i];
    weightedSum += recentCycles[i].cycleLength! * weight;
    totalWeight += weight;
  }

  return weightedSum / totalWeight;
}

/// Calculate prediction confidence based on cycle history and regularity
int calculatePredictionConfidence({
  required List<CycleModel> cycles,
  required CycleRegularity regularity,
  required int cyclesAhead,
}) {
  // Base confidence by regularity
  int baseConfidence;
  switch (regularity) {
    case CycleRegularity.regular:
      baseConfidence = 85;
      break;
    case CycleRegularity.mildlyIrregular:
      baseConfidence = 70;
      break;
    case CycleRegularity.irregular:
      baseConfidence = 50;
      break;
    case CycleRegularity.veryIrregular:
      baseConfidence = 30;
      break;
    case CycleRegularity.insufficient:
      baseConfidence = 40;
      break;
  }

  // Bonus for more historical data (up to +10%)
  final completedCycles = cycles.where((c) => c.cycleLength != null).length;
  final dataBonus = min(completedCycles, 12) * 0.8;

  // Decrease for predictions further in future (-5% per cycle ahead)
  final futureDecay = cyclesAhead * 5;

  return (baseConfidence + dataBonus - futureDecay).round().clamp(10, 95);
}

/// Calculate prediction range based on variability
(DateTime, DateTime) getPredictedPeriodRange({
  required DateTime lastPeriodStart,
  required int averageCycleLength,
  required double standardDeviation,
  required CycleRegularity regularity,
}) {
  int rangeBuffer;

  switch (regularity) {
    case CycleRegularity.regular:
      rangeBuffer = 2; // ±2 days
      break;
    case CycleRegularity.mildlyIrregular:
      rangeBuffer = standardDeviation.round().clamp(2, 5);
      break;
    case CycleRegularity.irregular:
      rangeBuffer = (standardDeviation * 1.5).round().clamp(4, 10);
      break;
    case CycleRegularity.veryIrregular:
      rangeBuffer = (standardDeviation * 2).round().clamp(7, 14);
      break;
    case CycleRegularity.insufficient:
      rangeBuffer = 5;
      break;
  }

  final expectedDate = lastPeriodStart.add(Duration(days: averageCycleLength));

  return (
    expectedDate.subtract(Duration(days: rangeBuffer)),
    expectedDate.add(Duration(days: rangeBuffer)),
  );
}

/// Get ovulation range buffer based on regularity
int getOvulationRangeBuffer(CycleRegularity regularity) {
  switch (regularity) {
    case CycleRegularity.regular:
      return 1;
    case CycleRegularity.mildlyIrregular:
      return 2;
    case CycleRegularity.irregular:
      return 4;
    case CycleRegularity.veryIrregular:
      return 6;
    case CycleRegularity.insufficient:
      return 3;
  }
}

/// Get regularity description in Spanish
String getRegularityDescription(CycleRegularity regularity) {
  switch (regularity) {
    case CycleRegularity.regular:
      return 'Ciclo regular';
    case CycleRegularity.mildlyIrregular:
      return 'Ligeramente irregular';
    case CycleRegularity.irregular:
      return 'Ciclo irregular';
    case CycleRegularity.veryIrregular:
      return 'Muy irregular';
    case CycleRegularity.insufficient:
      return 'Datos insuficientes';
  }
}

/// Get advice based on regularity
String getRegularityAdvice(CycleRegularity regularity) {
  switch (regularity) {
    case CycleRegularity.regular:
      return 'Tus predicciones son muy confiables.';
    case CycleRegularity.mildlyIrregular:
      return 'Tus predicciones son aproximadas. Considera un rango de ±3 días.';
    case CycleRegularity.irregular:
      return 'Tu ciclo varía significativamente. Las predicciones muestran un rango amplio.';
    case CycleRegularity.veryIrregular:
      return 'Tu ciclo es muy variable. Considera consultar a un profesional de salud si esto te preocupa.';
    case CycleRegularity.insufficient:
      return 'Registra más ciclos para mejorar la precisión de las predicciones.';
  }
}

/// Get confidence note for predictions
String getConfidenceNote(CycleRegularity regularity, int cycleCount) {
  if (cycleCount < 3) {
    return 'Registra más ciclos para mejorar la precisión';
  }

  switch (regularity) {
    case CycleRegularity.regular:
      return 'Basado en $cycleCount ciclos regulares';
    case CycleRegularity.mildlyIrregular:
      return 'Tu ciclo varía ligeramente';
    case CycleRegularity.irregular:
      return 'Ciclo irregular - se muestra rango amplio';
    case CycleRegularity.veryIrregular:
      return 'Ciclo muy variable';
    case CycleRegularity.insufficient:
      return 'Continúa registrando para más precisión';
  }
}
