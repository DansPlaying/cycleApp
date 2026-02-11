part of 'cycle_cubit.dart';

abstract class CycleState extends Equatable {
  const CycleState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class CycleInitial extends CycleState {
  const CycleInitial();
}

/// Loading cycle data
class CycleLoading extends CycleState {
  const CycleLoading();
}

/// Cycle data loaded successfully
class CycleLoaded extends CycleState {
  final CycleModel? currentCycle;
  final List<CycleModel> cycles;
  final List<PredictionModel> predictions;
  final List<DailyLogModel> dailyLogs;
  final int averageCycleLength;
  final int averagePeriodLength;
  final DateTime? lastPeriodStart;
  final CyclePhase currentPhase;
  final int? currentCycleDay;
  final int daysUntilNextPeriod;

  const CycleLoaded({
    this.currentCycle,
    this.cycles = const [],
    this.predictions = const [],
    this.dailyLogs = const [],
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
    this.lastPeriodStart,
    this.currentPhase = CyclePhase.unknown,
    this.currentCycleDay,
    this.daysUntilNextPeriod = -1,
  });

  CycleLoaded copyWith({
    CycleModel? currentCycle,
    List<CycleModel>? cycles,
    List<PredictionModel>? predictions,
    List<DailyLogModel>? dailyLogs,
    int? averageCycleLength,
    int? averagePeriodLength,
    DateTime? lastPeriodStart,
    CyclePhase? currentPhase,
    int? currentCycleDay,
    int? daysUntilNextPeriod,
  }) {
    return CycleLoaded(
      currentCycle: currentCycle ?? this.currentCycle,
      cycles: cycles ?? this.cycles,
      predictions: predictions ?? this.predictions,
      dailyLogs: dailyLogs ?? this.dailyLogs,
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
      lastPeriodStart: lastPeriodStart ?? this.lastPeriodStart,
      currentPhase: currentPhase ?? this.currentPhase,
      currentCycleDay: currentCycleDay ?? this.currentCycleDay,
      daysUntilNextPeriod: daysUntilNextPeriod ?? this.daysUntilNextPeriod,
    );
  }

  @override
  List<Object?> get props => [
        currentCycle,
        cycles,
        predictions,
        dailyLogs,
        averageCycleLength,
        averagePeriodLength,
        lastPeriodStart,
        currentPhase,
        currentCycleDay,
        daysUntilNextPeriod,
      ];
}

/// Error state
class CycleError extends CycleState {
  final String message;

  const CycleError(this.message);

  @override
  List<Object?> get props => [message];
}
