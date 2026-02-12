import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:cycleapp/src/core/utils/cycle_calculator.dart';
import 'package:cycleapp/src/core/utils/cycle_statistics.dart';

export 'package:cycleapp/src/core/utils/cycle_statistics.dart' show CycleRegularity;
import 'package:cycleapp/src/data/models/cycle_model.dart';
import 'package:cycleapp/src/data/models/daily_log_model.dart';
import 'package:cycleapp/src/data/models/prediction_model.dart';
import 'package:cycleapp/src/data/repositories/cycle_repository.dart';
import 'package:cycleapp/src/data/repositories/daily_log_repository.dart';
import 'package:cycleapp/src/data/repositories/prediction_repository.dart';
import 'package:cycleapp/src/data/repositories/user_repository.dart';

part 'cycle_state.dart';

class CycleCubit extends Cubit<CycleState> {
  final ICycleRepository _cycleRepository;
  final IDailyLogRepository _dailyLogRepository;
  final IPredictionRepository _predictionRepository;
  final IUserRepository _userRepository;

  StreamSubscription? _cyclesSubscription;
  String? _currentUserId;

  CycleCubit({
    required ICycleRepository cycleRepository,
    required IDailyLogRepository dailyLogRepository,
    required IPredictionRepository predictionRepository,
    required IUserRepository userRepository,
  })  : _cycleRepository = cycleRepository,
        _dailyLogRepository = dailyLogRepository,
        _predictionRepository = predictionRepository,
        _userRepository = userRepository,
        super(const CycleInitial());

  /// Initialize and load cycle data for a user
  Future<void> loadCycleData(String userId) async {
    _currentUserId = userId;
    emit(const CycleLoading());

    try {
      // Get user settings
      final user = await _userRepository.getUser(userId);
      if (user == null) {
        emit(const CycleError('Usuario no encontrado'));
        return;
      }

      // Load all data
      final cycles = await _cycleRepository.getCycles(userId);
      final predictions = await _predictionRepository.getFuturePredictions(userId);

      // Calculate statistics from history or use user settings
      final avgCycleLength = cycles.isNotEmpty
          ? calculateAverageCycleLength(cycles)
          : user.cycleSettings.averageCycleLength;
      final avgPeriodLength = cycles.isNotEmpty
          ? calculateAveragePeriodLength(cycles)
          : user.cycleSettings.averagePeriodLength;

      // Calculate regularity statistics
      final cycleRegularity = determineCycleRegularity(cycles);
      final cycleStdDev = calculateCycleStandardDeviation(cycles);
      final (minLength, maxLength) = getCycleLengthRange(cycles);

      // Determine last period start
      DateTime? lastPeriodStart;
      CycleModel? currentCycle;

      if (cycles.isNotEmpty) {
        currentCycle = cycles.first;
        lastPeriodStart = currentCycle.periodStartDate;
      } else if (user.cycleSettings.lastPeriodStartDate != null) {
        lastPeriodStart = user.cycleSettings.lastPeriodStartDate;
      }

      // Calculate current state
      final now = DateTime.now();
      int? currentCycleDay;
      CyclePhase currentPhase = CyclePhase.unknown;
      int daysUntilNextPeriod = -1;

      if (lastPeriodStart != null) {
        currentCycleDay = getCycleDay(now, lastPeriodStart, avgCycleLength);
        if (currentCycleDay != null) {
          currentPhase = getCyclePhase(
            cycleDay: currentCycleDay,
            cycleLength: avgCycleLength,
            periodLength: avgPeriodLength,
          );
        }
        daysUntilNextPeriod = getDaysUntilNextPeriod(
          lastPeriodStart: lastPeriodStart,
          cycleLength: avgCycleLength,
        );
      }

      emit(CycleLoaded(
        currentCycle: currentCycle,
        cycles: cycles,
        predictions: predictions,
        averageCycleLength: avgCycleLength,
        averagePeriodLength: avgPeriodLength,
        lastPeriodStart: lastPeriodStart,
        currentPhase: currentPhase,
        currentCycleDay: currentCycleDay,
        daysUntilNextPeriod: daysUntilNextPeriod,
        cycleRegularity: cycleRegularity,
        cycleStandardDeviation: cycleStdDev,
        minCycleLength: minLength,
        maxCycleLength: maxLength,
      ));

      // Subscribe to real-time updates
      _subscribeToUpdates(userId);
    } catch (e) {
      emit(CycleError('Error al cargar datos: ${e.toString()}'));
    }
  }

  void _subscribeToUpdates(String userId) {
    _cyclesSubscription?.cancel();
    _cyclesSubscription = _cycleRepository.watchCycles(userId).listen((cycles) {
      if (state is CycleLoaded) {
        final currentState = state as CycleLoaded;
        final avgCycleLength = cycles.isNotEmpty
            ? calculateAverageCycleLength(cycles)
            : currentState.averageCycleLength;
        final avgPeriodLength = cycles.isNotEmpty
            ? calculateAveragePeriodLength(cycles)
            : currentState.averagePeriodLength;

        // Calculate regularity statistics
        final cycleRegularity = determineCycleRegularity(cycles);
        final cycleStdDev = calculateCycleStandardDeviation(cycles);
        final (minLength, maxLength) = getCycleLengthRange(cycles);

        DateTime? lastPeriodStart;
        CycleModel? currentCycle;

        if (cycles.isNotEmpty) {
          currentCycle = cycles.first;
          lastPeriodStart = currentCycle.periodStartDate;
        }

        final now = DateTime.now();
        int? currentCycleDay;
        CyclePhase currentPhase = CyclePhase.unknown;
        int daysUntilNextPeriod = -1;

        if (lastPeriodStart != null) {
          currentCycleDay = getCycleDay(now, lastPeriodStart, avgCycleLength);
          if (currentCycleDay != null) {
            currentPhase = getCyclePhase(
              cycleDay: currentCycleDay,
              cycleLength: avgCycleLength,
              periodLength: avgPeriodLength,
            );
          }
          daysUntilNextPeriod = getDaysUntilNextPeriod(
            lastPeriodStart: lastPeriodStart,
            cycleLength: avgCycleLength,
          );
        }

        emit(currentState.copyWith(
          currentCycle: currentCycle,
          cycles: cycles,
          averageCycleLength: avgCycleLength,
          averagePeriodLength: avgPeriodLength,
          lastPeriodStart: lastPeriodStart,
          currentPhase: currentPhase,
          currentCycleDay: currentCycleDay,
          daysUntilNextPeriod: daysUntilNextPeriod,
          cycleRegularity: cycleRegularity,
          cycleStandardDeviation: cycleStdDev,
          minCycleLength: minLength,
          maxCycleLength: maxLength,
        ));
      }
    });
  }

  /// Log a new period start
  Future<void> logPeriodStart(DateTime date) async {
    if (_currentUserId == null) return;

    try {
      await _cycleRepository.startCycle(_currentUserId!, date);

      // Regenerate predictions
      await _regeneratePredictions();
    } catch (e) {
      emit(CycleError('Error al registrar período: ${e.toString()}'));
    }
  }

  /// Log period end
  Future<void> logPeriodEnd(DateTime date) async {
    if (_currentUserId == null) return;
    if (state is! CycleLoaded) return;

    final currentState = state as CycleLoaded;
    if (currentState.currentCycle == null) return;

    try {
      await _cycleRepository.endPeriod(
        _currentUserId!,
        currentState.currentCycle!.id,
        date,
      );
    } catch (e) {
      emit(CycleError('Error al registrar fin de período: ${e.toString()}'));
    }
  }

  /// Regenerate future predictions
  Future<void> _regeneratePredictions() async {
    if (_currentUserId == null) return;
    if (state is! CycleLoaded) return;

    final currentState = state as CycleLoaded;
    if (currentState.lastPeriodStart == null) return;

    try {
      // Clear existing future predictions
      await _predictionRepository.clearFuturePredictions(_currentUserId!);

      // Generate new predictions with enhanced algorithm
      final predictions = generatePredictionsEnhanced(
        userId: _currentUserId!,
        lastPeriodStart: currentState.lastPeriodStart!,
        cycleHistory: currentState.cycles,
        periodLength: currentState.averagePeriodLength,
        averageCycleLength: currentState.averageCycleLength,
      );

      await _predictionRepository.savePredictions(predictions);

      // Update state
      emit(currentState.copyWith(predictions: predictions));
    } catch (e) {
      // Don't emit error for prediction failures, just log
    }
  }

  /// Get colors for a specific date
  List<dynamic> getDayColors(DateTime date) {
    if (state is! CycleLoaded) {
      return [null, null, null];
    }

    final currentState = state as CycleLoaded;

    return getDayColorsFromCycle(
      date: date,
      lastPeriodStart: currentState.lastPeriodStart,
      cycleLength: currentState.averageCycleLength,
      periodLength: currentState.averagePeriodLength,
      predictions: currentState.predictions,
    );
  }

  /// Get daily log for a specific date
  Future<DailyLogModel?> getDailyLog(DateTime date) async {
    if (_currentUserId == null) return null;
    return _dailyLogRepository.getLog(_currentUserId!, date);
  }

  /// Save daily log
  Future<void> saveDailyLog(DailyLogModel log) async {
    if (_currentUserId == null) return;

    try {
      await _dailyLogRepository.saveLog(log);

      // If the log has period data, check if we need to update cycle
      if (log.hasPeriodData) {
        // This could trigger period detection logic
      }
    } catch (e) {
      emit(CycleError('Error al guardar registro: ${e.toString()}'));
    }
  }

  /// Load daily logs for a month
  Future<List<DailyLogModel>> getLogsForMonth(int year, int month) async {
    if (_currentUserId == null) return [];
    return _dailyLogRepository.getLogsForMonth(_currentUserId!, year, month);
  }

  @override
  Future<void> close() {
    _cyclesSubscription?.cancel();
    return super.close();
  }
}
