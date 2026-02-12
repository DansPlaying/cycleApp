import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum TrackingGoal {
  health,
  pregnancy,
  avoidPregnancy,
}

class NotificationPreferences extends Equatable {
  final bool periodReminder;
  final int periodReminderDays; // Days before period to remind
  final bool fertileWindowReminder;
  final bool dailyTrackingReminder;
  final TimeOfDay? dailyReminderTime;

  const NotificationPreferences({
    this.periodReminder = true,
    this.periodReminderDays = 2,
    this.fertileWindowReminder = true,
    this.dailyTrackingReminder = false,
    this.dailyReminderTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'periodReminder': periodReminder,
      'periodReminderDays': periodReminderDays,
      'fertileWindowReminder': fertileWindowReminder,
      'dailyTrackingReminder': dailyTrackingReminder,
      'dailyReminderTime': dailyReminderTime != null
          ? {'hour': dailyReminderTime!.hour, 'minute': dailyReminderTime!.minute}
          : null,
    };
  }

  factory NotificationPreferences.fromMap(Map<String, dynamic> map) {
    return NotificationPreferences(
      periodReminder: map['periodReminder'] ?? true,
      periodReminderDays: map['periodReminderDays'] ?? 2,
      fertileWindowReminder: map['fertileWindowReminder'] ?? true,
      dailyTrackingReminder: map['dailyTrackingReminder'] ?? false,
      dailyReminderTime: map['dailyReminderTime'] != null
          ? TimeOfDay(
              hour: map['dailyReminderTime']['hour'],
              minute: map['dailyReminderTime']['minute'],
            )
          : null,
    );
  }

  @override
  List<Object?> get props => [
        periodReminder,
        periodReminderDays,
        fertileWindowReminder,
        dailyTrackingReminder,
        dailyReminderTime,
      ];
}

class TimeOfDay extends Equatable {
  final int hour;
  final int minute;

  const TimeOfDay({required this.hour, required this.minute});

  @override
  List<Object?> get props => [hour, minute];
}

class CycleSettings extends Equatable {
  final int averageCycleLength;
  final int averagePeriodLength;
  final DateTime? lastPeriodStartDate;
  final TrackingGoal trackingGoal;

  const CycleSettings({
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
    this.lastPeriodStartDate,
    this.trackingGoal = TrackingGoal.health,
  });

  Map<String, dynamic> toMap() {
    return {
      'averageCycleLength': averageCycleLength,
      'averagePeriodLength': averagePeriodLength,
      'lastPeriodStartDate': lastPeriodStartDate != null
          ? Timestamp.fromDate(lastPeriodStartDate!)
          : null,
      'trackingGoal': trackingGoal.name,
    };
  }

  factory CycleSettings.fromMap(Map<String, dynamic> map) {
    return CycleSettings(
      averageCycleLength: map['averageCycleLength'] ?? 28,
      averagePeriodLength: map['averagePeriodLength'] ?? 5,
      lastPeriodStartDate: map['lastPeriodStartDate'] != null
          ? (map['lastPeriodStartDate'] as Timestamp).toDate()
          : null,
      trackingGoal: TrackingGoal.values.firstWhere(
        (e) => e.name == map['trackingGoal'],
        orElse: () => TrackingGoal.health,
      ),
    );
  }

  CycleSettings copyWith({
    int? averageCycleLength,
    int? averagePeriodLength,
    DateTime? lastPeriodStartDate,
    TrackingGoal? trackingGoal,
  }) {
    return CycleSettings(
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
      lastPeriodStartDate: lastPeriodStartDate ?? this.lastPeriodStartDate,
      trackingGoal: trackingGoal ?? this.trackingGoal,
    );
  }

  @override
  List<Object?> get props => [
        averageCycleLength,
        averagePeriodLength,
        lastPeriodStartDate,
        trackingGoal,
      ];
}

class UserModel extends Equatable {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CycleSettings cycleSettings;
  final NotificationPreferences notificationPreferences;
  final bool onboardingCompleted;
  final String? fcmToken;

  const UserModel({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
    this.cycleSettings = const CycleSettings(),
    this.notificationPreferences = const NotificationPreferences(),
    this.onboardingCompleted = false,
    this.fcmToken,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'cycleSettings': cycleSettings.toMap(),
      'notificationPreferences': notificationPreferences.toMap(),
      'onboardingCompleted': onboardingCompleted,
      'fcmToken': fcmToken,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    final now = DateTime.now();
    return UserModel(
      uid: documentId,
      email: map['email'],
      displayName: map['displayName'],
      photoUrl: map['photoUrl'],
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : now,
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : now,
      cycleSettings: map['cycleSettings'] != null
          ? CycleSettings.fromMap(map['cycleSettings'])
          : const CycleSettings(),
      notificationPreferences: map['notificationPreferences'] != null
          ? NotificationPreferences.fromMap(map['notificationPreferences'])
          : const NotificationPreferences(),
      onboardingCompleted: map['onboardingCompleted'] ?? false,
      fcmToken: map['fcmToken'],
    );
  }

  factory UserModel.fromFirebaseUser({
    required String uid,
    String? email,
    String? displayName,
    String? photoUrl,
  }) {
    final now = DateTime.now();
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      createdAt: now,
      updatedAt: now,
    );
  }

  UserModel copyWith({
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? updatedAt,
    CycleSettings? cycleSettings,
    NotificationPreferences? notificationPreferences,
    bool? onboardingCompleted,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      cycleSettings: cycleSettings ?? this.cycleSettings,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        photoUrl,
        createdAt,
        updatedAt,
        cycleSettings,
        notificationPreferences,
        onboardingCompleted,
        fcmToken,
      ];
}
