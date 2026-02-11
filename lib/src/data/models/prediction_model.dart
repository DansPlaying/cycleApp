import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Types of predictions the app can make
enum PredictionType {
  period,
  fertile,
  ovulation,
}

/// A date range representing a prediction window
class DateRange extends Equatable {
  final DateTime start;
  final DateTime end;

  const DateRange({required this.start, required this.end});

  /// Check if a date falls within this range
  bool contains(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(start.year, start.month, start.day);
    final normalizedEnd = DateTime(end.year, end.month, end.day);
    return !normalizedDate.isBefore(normalizedStart) &&
        !normalizedDate.isAfter(normalizedEnd);
  }

  /// Get the number of days in this range
  int get lengthInDays => end.difference(start).inDays + 1;

  Map<String, dynamic> toMap() {
    return {
      'start': Timestamp.fromDate(start),
      'end': Timestamp.fromDate(end),
    };
  }

  factory DateRange.fromMap(Map<String, dynamic> map) {
    return DateRange(
      start: (map['start'] as Timestamp).toDate(),
      end: (map['end'] as Timestamp).toDate(),
    );
  }

  @override
  List<Object?> get props => [start, end];
}

/// Model for storing cycle predictions
class PredictionModel extends Equatable {
  final String id;
  final String oderId;
  final PredictionType type;
  final DateRange predictedRange;
  final DateTime calculatedAt;
  final int confidence; // 0-100 percentage
  final String? basedOnCycleId; // The cycle this prediction is based on

  const PredictionModel({
    required this.id,
    required this.oderId,
    required this.type,
    required this.predictedRange,
    required this.calculatedAt,
    this.confidence = 50,
    this.basedOnCycleId,
  });

  /// Check if the predicted event should occur on a specific date
  bool isOnDate(DateTime date) => predictedRange.contains(date);

  /// Check if this prediction is for a future date
  bool get isFuture => predictedRange.start.isAfter(DateTime.now());

  Map<String, dynamic> toMap() {
    return {
      'userId': oderId,
      'type': type.name,
      'predictedRange': predictedRange.toMap(),
      'calculatedAt': Timestamp.fromDate(calculatedAt),
      'confidence': confidence,
      'basedOnCycleId': basedOnCycleId,
    };
  }

  factory PredictionModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PredictionModel(
      id: documentId,
      oderId: map['userId'],
      type: PredictionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => PredictionType.period,
      ),
      predictedRange: DateRange.fromMap(map['predictedRange']),
      calculatedAt: (map['calculatedAt'] as Timestamp).toDate(),
      confidence: map['confidence'] ?? 50,
      basedOnCycleId: map['basedOnCycleId'],
    );
  }

  factory PredictionModel.periodPrediction({
    required String oderId,
    required DateTime startDate,
    required int periodLength,
    int confidence = 50,
    String? basedOnCycleId,
  }) {
    return PredictionModel(
      id: '',
      oderId: oderId,
      type: PredictionType.period,
      predictedRange: DateRange(
        start: startDate,
        end: startDate.add(Duration(days: periodLength - 1)),
      ),
      calculatedAt: DateTime.now(),
      confidence: confidence,
      basedOnCycleId: basedOnCycleId,
    );
  }

  factory PredictionModel.fertilePrediction({
    required String oderId,
    required DateTime ovulationDate,
    int confidence = 50,
    String? basedOnCycleId,
  }) {
    // Fertile window is typically 5 days before ovulation to 1 day after
    return PredictionModel(
      id: '',
      oderId: oderId,
      type: PredictionType.fertile,
      predictedRange: DateRange(
        start: ovulationDate.subtract(const Duration(days: 5)),
        end: ovulationDate.add(const Duration(days: 1)),
      ),
      calculatedAt: DateTime.now(),
      confidence: confidence,
      basedOnCycleId: basedOnCycleId,
    );
  }

  factory PredictionModel.ovulationPrediction({
    required String oderId,
    required DateTime ovulationDate,
    int confidence = 50,
    String? basedOnCycleId,
  }) {
    return PredictionModel(
      id: '',
      oderId: oderId,
      type: PredictionType.ovulation,
      predictedRange: DateRange(
        start: ovulationDate,
        end: ovulationDate,
      ),
      calculatedAt: DateTime.now(),
      confidence: confidence,
      basedOnCycleId: basedOnCycleId,
    );
  }

  PredictionModel copyWith({
    String? id,
    PredictionType? type,
    DateRange? predictedRange,
    DateTime? calculatedAt,
    int? confidence,
    String? basedOnCycleId,
  }) {
    return PredictionModel(
      id: id ?? this.id,
      oderId: oderId,
      type: type ?? this.type,
      predictedRange: predictedRange ?? this.predictedRange,
      calculatedAt: calculatedAt ?? this.calculatedAt,
      confidence: confidence ?? this.confidence,
      basedOnCycleId: basedOnCycleId ?? this.basedOnCycleId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        oderId,
        type,
        predictedRange,
        calculatedAt,
        confidence,
        basedOnCycleId,
      ];
}
