import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Represents a complete menstrual cycle record
class CycleModel extends Equatable {
  final String id;
  final String oderId;
  final DateTime periodStartDate;
  final DateTime? periodEndDate;
  final int? cycleLength; // Calculated when next period starts
  final int? periodLength; // Calculated from start to end date
  final DateTime createdAt;
  final DateTime updatedAt;

  const CycleModel({
    required this.id,
    required this.oderId,
    required this.periodStartDate,
    this.periodEndDate,
    this.cycleLength,
    this.periodLength,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Checks if the period is still ongoing (no end date)
  bool get isOngoing => periodEndDate == null;

  /// Calculate period length from dates
  int? get calculatedPeriodLength {
    if (periodEndDate == null) return null;
    return periodEndDate!.difference(periodStartDate).inDays + 1;
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': oderId,
      'periodStartDate': Timestamp.fromDate(periodStartDate),
      'periodEndDate':
          periodEndDate != null ? Timestamp.fromDate(periodEndDate!) : null,
      'cycleLength': cycleLength,
      'periodLength': periodLength ?? calculatedPeriodLength,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory CycleModel.fromMap(Map<String, dynamic> map, String documentId) {
    return CycleModel(
      id: documentId,
      oderId: map['userId'],
      periodStartDate: (map['periodStartDate'] as Timestamp).toDate(),
      periodEndDate: map['periodEndDate'] != null
          ? (map['periodEndDate'] as Timestamp).toDate()
          : null,
      cycleLength: map['cycleLength'],
      periodLength: map['periodLength'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  factory CycleModel.startNew({
    required String oderId,
    required DateTime periodStartDate,
  }) {
    final now = DateTime.now();
    return CycleModel(
      id: '', // Will be assigned by Firestore
      oderId: oderId,
      periodStartDate: periodStartDate,
      createdAt: now,
      updatedAt: now,
    );
  }

  CycleModel copyWith({
    String? id,
    DateTime? periodStartDate,
    DateTime? periodEndDate,
    int? cycleLength,
    int? periodLength,
    DateTime? updatedAt,
  }) {
    return CycleModel(
      id: id ?? this.id,
      oderId: oderId,
      periodStartDate: periodStartDate ?? this.periodStartDate,
      periodEndDate: periodEndDate ?? this.periodEndDate,
      cycleLength: cycleLength ?? this.cycleLength,
      periodLength: periodLength ?? this.periodLength,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Mark the period as ended
  CycleModel endPeriod(DateTime endDate) {
    return copyWith(
      periodEndDate: endDate,
      periodLength: endDate.difference(periodStartDate).inDays + 1,
    );
  }

  /// Set the cycle length (when next period starts)
  CycleModel setCycleLength(int length) {
    return copyWith(cycleLength: length);
  }

  @override
  List<Object?> get props => [
        id,
        oderId,
        periodStartDate,
        periodEndDate,
        cycleLength,
        periodLength,
        createdAt,
        updatedAt,
      ];
}
