import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Flow intensity for period tracking
enum FlowIntensity {
  none,
  light, // Ligero
  moderate, // Moderado
  heavy, // Fuerte
  intense, // Intenso
}

/// Spotting color
enum SpottingColor {
  none,
  red, // Rojo
  brown, // Marron
}

/// Energy level
enum EnergyLevel {
  ok,
  exhausted, // Agotamiento
  tired, // Cansancio
  vital, // Vitalidad
  highPerformance, // Alto rendimiento
}

/// Cervical mucus type
enum CervicalMucus {
  none, // Ninguna
  sticky, // Pegajosa
  creamy, // Cremosa
  eggWhite, // Clara de Huevo
  atypical, // Atipica
}

/// Stool condition
enum StoolCondition {
  ok,
  constipation, // Estrenimiento
  diarrhea, // Diarrea
}

/// Work limitation level
enum WorkLimitation {
  none, // Sin limitacion
  mild, // Leve
  moderate, // Moderada
  severe, // Severa
  totalIncapacity, // Incapacidad total
}

/// Sociability level
enum SociabilityLevel {
  normal,
  withEffort, // Con esfuerzo
  tendencyToIsolate, // Tendencia a aislarse
}

/// Physical activity limitation
enum PhysicalActivityLimitation {
  none, // Sin limitacion
  mild, // Leve
  moderate, // Moderada
  severe, // Severa
  totalIncapacity, // Incapacidad total
}

/// Daily symptoms log
class DailyLogModel extends Equatable {
  final String id;
  final String oderId;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Single select symptoms
  final FlowIntensity? flowIntensity;
  final SpottingColor? spotting;
  final EnergyLevel? energy;
  final bool hasPMS; // SPM
  final CervicalMucus? cervicalMucus;
  final StoolCondition? stool;
  final WorkLimitation? workLimitation;
  final SociabilityLevel? sociability;
  final PhysicalActivityLimitation? physicalActivity;

  // Multi-select symptoms
  final List<String> feelings; // Sentimiento
  final List<String> pains; // Dolor
  final List<String> sexualLife; // Vida sexual
  final List<String> digestion; // Digestion

  // Notes
  final String? notes;

  const DailyLogModel({
    required this.id,
    required this.oderId,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.flowIntensity,
    this.spotting,
    this.energy,
    this.hasPMS = false,
    this.cervicalMucus,
    this.stool,
    this.workLimitation,
    this.sociability,
    this.physicalActivity,
    this.feelings = const [],
    this.pains = const [],
    this.sexualLife = const [],
    this.digestion = const [],
    this.notes,
  });

  /// Check if any period-related data is logged
  bool get hasPeriodData =>
      flowIntensity != null && flowIntensity != FlowIntensity.none;

  /// Get date as string key (YYYY-MM-DD format)
  String get dateKey =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() {
    return {
      'userId': oderId,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'flowIntensity': flowIntensity?.name,
      'spotting': spotting?.name,
      'energy': energy?.name,
      'hasPMS': hasPMS,
      'cervicalMucus': cervicalMucus?.name,
      'stool': stool?.name,
      'workLimitation': workLimitation?.name,
      'sociability': sociability?.name,
      'physicalActivity': physicalActivity?.name,
      'feelings': feelings,
      'pains': pains,
      'sexualLife': sexualLife,
      'digestion': digestion,
      'notes': notes,
    };
  }

  factory DailyLogModel.fromMap(Map<String, dynamic> map, String documentId) {
    return DailyLogModel(
      id: documentId,
      oderId: map['userId'],
      date: (map['date'] as Timestamp).toDate(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      flowIntensity: _parseEnum(map['flowIntensity'], FlowIntensity.values),
      spotting: _parseEnum(map['spotting'], SpottingColor.values),
      energy: _parseEnum(map['energy'], EnergyLevel.values),
      hasPMS: map['hasPMS'] ?? false,
      cervicalMucus: _parseEnum(map['cervicalMucus'], CervicalMucus.values),
      stool: _parseEnum(map['stool'], StoolCondition.values),
      workLimitation: _parseEnum(map['workLimitation'], WorkLimitation.values),
      sociability: _parseEnum(map['sociability'], SociabilityLevel.values),
      physicalActivity:
          _parseEnum(map['physicalActivity'], PhysicalActivityLimitation.values),
      feelings: List<String>.from(map['feelings'] ?? []),
      pains: List<String>.from(map['pains'] ?? []),
      sexualLife: List<String>.from(map['sexualLife'] ?? []),
      digestion: List<String>.from(map['digestion'] ?? []),
      notes: map['notes'],
    );
  }

  static T? _parseEnum<T extends Enum>(String? value, List<T> values) {
    if (value == null) return null;
    return values.firstWhere(
      (e) => e.name == value,
      orElse: () => values.first,
    );
  }

  factory DailyLogModel.forDate({
    required String oderId,
    required DateTime date,
  }) {
    final now = DateTime.now();
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return DailyLogModel(
      id: '',
      oderId: oderId,
      date: normalizedDate,
      createdAt: now,
      updatedAt: now,
    );
  }

  DailyLogModel copyWith({
    String? id,
    DateTime? date,
    DateTime? updatedAt,
    FlowIntensity? flowIntensity,
    SpottingColor? spotting,
    EnergyLevel? energy,
    bool? hasPMS,
    CervicalMucus? cervicalMucus,
    StoolCondition? stool,
    WorkLimitation? workLimitation,
    SociabilityLevel? sociability,
    PhysicalActivityLimitation? physicalActivity,
    List<String>? feelings,
    List<String>? pains,
    List<String>? sexualLife,
    List<String>? digestion,
    String? notes,
  }) {
    return DailyLogModel(
      id: id ?? this.id,
      oderId: oderId,
      date: date ?? this.date,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      flowIntensity: flowIntensity ?? this.flowIntensity,
      spotting: spotting ?? this.spotting,
      energy: energy ?? this.energy,
      hasPMS: hasPMS ?? this.hasPMS,
      cervicalMucus: cervicalMucus ?? this.cervicalMucus,
      stool: stool ?? this.stool,
      workLimitation: workLimitation ?? this.workLimitation,
      sociability: sociability ?? this.sociability,
      physicalActivity: physicalActivity ?? this.physicalActivity,
      feelings: feelings ?? this.feelings,
      pains: pains ?? this.pains,
      sexualLife: sexualLife ?? this.sexualLife,
      digestion: digestion ?? this.digestion,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        oderId,
        date,
        createdAt,
        updatedAt,
        flowIntensity,
        spotting,
        energy,
        hasPMS,
        cervicalMucus,
        stool,
        workLimitation,
        sociability,
        physicalActivity,
        feelings,
        pains,
        sexualLife,
        digestion,
        notes,
      ];
}
