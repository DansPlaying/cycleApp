import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cycleapp/src/data/models/cycle_model.dart';

/// Abstract interface for cycle data operations
abstract class ICycleRepository {
  /// Get all cycles for a user, ordered by start date descending
  Future<List<CycleModel>> getCycles(String userId);

  /// Get the current (most recent) cycle
  Future<CycleModel?> getCurrentCycle(String userId);

  /// Get a specific cycle by ID
  Future<CycleModel?> getCycle(String userId, String cycleId);

  /// Start a new cycle (period start)
  Future<CycleModel> startCycle(String userId, DateTime periodStartDate);

  /// End the current period
  Future<void> endPeriod(String userId, String cycleId, DateTime endDate);

  /// Update cycle length (called when next period starts)
  Future<void> updateCycleLength(String userId, String cycleId, int length);

  /// Delete a cycle record
  Future<void> deleteCycle(String userId, String cycleId);

  /// Stream cycles for real-time updates
  Stream<List<CycleModel>> watchCycles(String userId);

  /// Get cycles within a date range
  Future<List<CycleModel>> getCyclesInRange(
      String userId, DateTime start, DateTime end);

  /// Calculate average cycle length from history
  Future<int> calculateAverageCycleLength(String userId, {int historyCount = 6});

  /// Calculate average period length from history
  Future<int> calculateAveragePeriodLength(String userId, {int historyCount = 6});
}

/// Firestore implementation of ICycleRepository
class FirestoreCycleRepository implements ICycleRepository {
  final FirebaseFirestore _firestore;

  FirestoreCycleRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _cyclesCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('cycles');

  @override
  Future<List<CycleModel>> getCycles(String userId) async {
    final snapshot = await _cyclesCollection(userId)
        .orderBy('periodStartDate', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => CycleModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<CycleModel?> getCurrentCycle(String userId) async {
    final snapshot = await _cyclesCollection(userId)
        .orderBy('periodStartDate', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return CycleModel.fromMap(doc.data(), doc.id);
  }

  @override
  Future<CycleModel?> getCycle(String userId, String cycleId) async {
    final doc = await _cyclesCollection(userId).doc(cycleId).get();
    if (!doc.exists || doc.data() == null) return null;
    return CycleModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<CycleModel> startCycle(String userId, DateTime periodStartDate) async {
    // First, close the previous cycle if it exists
    final previousCycle = await getCurrentCycle(userId);
    if (previousCycle != null) {
      // Calculate the cycle length
      final cycleLength =
          periodStartDate.difference(previousCycle.periodStartDate).inDays;
      await updateCycleLength(userId, previousCycle.id, cycleLength);
    }

    // Create new cycle
    final cycle = CycleModel.startNew(
      oderId: userId,
      periodStartDate: periodStartDate,
    );

    final docRef = await _cyclesCollection(userId).add(cycle.toMap());
    return cycle.copyWith(id: docRef.id);
  }

  @override
  Future<void> endPeriod(
      String userId, String cycleId, DateTime endDate) async {
    final cycle = await getCycle(userId, cycleId);
    if (cycle == null) return;

    final updatedCycle = cycle.endPeriod(endDate);
    await _cyclesCollection(userId).doc(cycleId).update({
      'periodEndDate': Timestamp.fromDate(endDate),
      'periodLength': updatedCycle.periodLength,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> updateCycleLength(
      String userId, String cycleId, int length) async {
    await _cyclesCollection(userId).doc(cycleId).update({
      'cycleLength': length,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> deleteCycle(String userId, String cycleId) async {
    await _cyclesCollection(userId).doc(cycleId).delete();
  }

  @override
  Stream<List<CycleModel>> watchCycles(String userId) {
    return _cyclesCollection(userId)
        .orderBy('periodStartDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CycleModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<List<CycleModel>> getCyclesInRange(
      String userId, DateTime start, DateTime end) async {
    final snapshot = await _cyclesCollection(userId)
        .where('periodStartDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('periodStartDate', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('periodStartDate', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => CycleModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<int> calculateAverageCycleLength(String userId,
      {int historyCount = 6}) async {
    final cycles = await getCycles(userId);
    final completedCycles =
        cycles.where((c) => c.cycleLength != null).take(historyCount).toList();

    if (completedCycles.isEmpty) return 28; // Default

    final total =
        completedCycles.fold<int>(0, (acc, c) => acc + c.cycleLength!);
    return (total / completedCycles.length).round();
  }

  @override
  Future<int> calculateAveragePeriodLength(String userId,
      {int historyCount = 6}) async {
    final cycles = await getCycles(userId);
    final completedCycles =
        cycles.where((c) => c.periodLength != null).take(historyCount).toList();

    if (completedCycles.isEmpty) return 5; // Default

    final total =
        completedCycles.fold<int>(0, (acc, c) => acc + c.periodLength!);
    return (total / completedCycles.length).round();
  }
}
