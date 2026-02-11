import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cycleapp/src/data/models/daily_log_model.dart';

/// Abstract interface for daily log operations
abstract class IDailyLogRepository {
  /// Get log for a specific date
  Future<DailyLogModel?> getLog(String userId, DateTime date);

  /// Get logs for a date range
  Future<List<DailyLogModel>> getLogsInRange(
      String userId, DateTime start, DateTime end);

  /// Save or update a daily log
  Future<DailyLogModel> saveLog(DailyLogModel log);

  /// Delete a log
  Future<void> deleteLog(String userId, DateTime date);

  /// Stream log for a specific date
  Stream<DailyLogModel?> watchLog(String userId, DateTime date);

  /// Stream logs for a date range
  Stream<List<DailyLogModel>> watchLogsInRange(
      String userId, DateTime start, DateTime end);

  /// Get all logs with period data (for cycle detection)
  Future<List<DailyLogModel>> getLogsWithPeriodData(String userId);

  /// Get logs for a specific month
  Future<List<DailyLogModel>> getLogsForMonth(String userId, int year, int month);
}

/// Firestore implementation of IDailyLogRepository
class FirestoreDailyLogRepository implements IDailyLogRepository {
  final FirebaseFirestore _firestore;

  FirestoreDailyLogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _logsCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('dailyLogs');

  /// Convert date to document ID (YYYY-MM-DD format)
  String _dateToDocId(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Normalize date to midnight
  DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  @override
  Future<DailyLogModel?> getLog(String userId, DateTime date) async {
    final docId = _dateToDocId(date);
    final doc = await _logsCollection(userId).doc(docId).get();
    if (!doc.exists || doc.data() == null) return null;
    return DailyLogModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<List<DailyLogModel>> getLogsInRange(
      String userId, DateTime start, DateTime end) async {
    final normalizedStart = _normalizeDate(start);
    final normalizedEnd = _normalizeDate(end);

    final snapshot = await _logsCollection(userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(normalizedStart))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(normalizedEnd))
        .orderBy('date', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => DailyLogModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<DailyLogModel> saveLog(DailyLogModel log) async {
    final docId = _dateToDocId(log.date);
    final existingDoc = await _logsCollection(log.oderId).doc(docId).get();

    DailyLogModel logToSave;
    if (existingDoc.exists) {
      // Update existing
      logToSave = log.copyWith(
        id: docId,
        updatedAt: DateTime.now(),
      );
      await _logsCollection(log.oderId).doc(docId).update(logToSave.toMap());
    } else {
      // Create new
      logToSave = DailyLogModel(
        id: docId,
        oderId: log.oderId,
        date: _normalizeDate(log.date),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        flowIntensity: log.flowIntensity,
        spotting: log.spotting,
        energy: log.energy,
        hasPMS: log.hasPMS,
        cervicalMucus: log.cervicalMucus,
        stool: log.stool,
        workLimitation: log.workLimitation,
        sociability: log.sociability,
        physicalActivity: log.physicalActivity,
        feelings: log.feelings,
        pains: log.pains,
        sexualLife: log.sexualLife,
        digestion: log.digestion,
        notes: log.notes,
      );
      await _logsCollection(log.oderId).doc(docId).set(logToSave.toMap());
    }

    return logToSave;
  }

  @override
  Future<void> deleteLog(String userId, DateTime date) async {
    final docId = _dateToDocId(date);
    await _logsCollection(userId).doc(docId).delete();
  }

  @override
  Stream<DailyLogModel?> watchLog(String userId, DateTime date) {
    final docId = _dateToDocId(date);
    return _logsCollection(userId).doc(docId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return DailyLogModel.fromMap(doc.data()!, doc.id);
    });
  }

  @override
  Stream<List<DailyLogModel>> watchLogsInRange(
      String userId, DateTime start, DateTime end) {
    final normalizedStart = _normalizeDate(start);
    final normalizedEnd = _normalizeDate(end);

    return _logsCollection(userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(normalizedStart))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(normalizedEnd))
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DailyLogModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<List<DailyLogModel>> getLogsWithPeriodData(String userId) async {
    final snapshot = await _logsCollection(userId)
        .where('flowIntensity', isNull: false)
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => DailyLogModel.fromMap(doc.data(), doc.id))
        .where((log) => log.hasPeriodData)
        .toList();
  }

  @override
  Future<List<DailyLogModel>> getLogsForMonth(
      String userId, int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0); // Last day of month
    return getLogsInRange(userId, start, end);
  }
}
