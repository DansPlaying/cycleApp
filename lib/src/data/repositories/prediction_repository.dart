import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cycleapp/src/data/models/prediction_model.dart';

/// Abstract interface for prediction operations
abstract class IPredictionRepository {
  /// Get all predictions for a user
  Future<List<PredictionModel>> getPredictions(String userId);

  /// Get predictions of a specific type
  Future<List<PredictionModel>> getPredictionsByType(
      String userId, PredictionType type);

  /// Get future predictions only
  Future<List<PredictionModel>> getFuturePredictions(String userId);

  /// Get predictions for a date range
  Future<List<PredictionModel>> getPredictionsInRange(
      String userId, DateTime start, DateTime end);

  /// Save a prediction
  Future<PredictionModel> savePrediction(PredictionModel prediction);

  /// Save multiple predictions (batch)
  Future<void> savePredictions(List<PredictionModel> predictions);

  /// Delete a prediction
  Future<void> deletePrediction(String userId, String predictionId);

  /// Delete all predictions of a specific type
  Future<void> deletePredictionsByType(String userId, PredictionType type);

  /// Clear all future predictions (for recalculation)
  Future<void> clearFuturePredictions(String userId);

  /// Stream predictions
  Stream<List<PredictionModel>> watchPredictions(String userId);

  /// Get the next predicted period
  Future<PredictionModel?> getNextPeriodPrediction(String userId);

  /// Get the next fertile window
  Future<PredictionModel?> getNextFertilePrediction(String userId);
}

/// Firestore implementation of IPredictionRepository
class FirestorePredictionRepository implements IPredictionRepository {
  final FirebaseFirestore _firestore;

  FirestorePredictionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _predictionsCollection(
          String userId) =>
      _firestore.collection('users').doc(userId).collection('predictions');

  @override
  Future<List<PredictionModel>> getPredictions(String userId) async {
    final snapshot = await _predictionsCollection(userId)
        .orderBy('predictedRange.start', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => PredictionModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<PredictionModel>> getPredictionsByType(
      String userId, PredictionType type) async {
    final snapshot = await _predictionsCollection(userId)
        .where('type', isEqualTo: type.name)
        .orderBy('predictedRange.start', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => PredictionModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<PredictionModel>> getFuturePredictions(String userId) async {
    final now = DateTime.now();
    final snapshot = await _predictionsCollection(userId)
        .where('predictedRange.start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .orderBy('predictedRange.start', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => PredictionModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<PredictionModel>> getPredictionsInRange(
      String userId, DateTime start, DateTime end) async {
    final snapshot = await _predictionsCollection(userId)
        .where('predictedRange.start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('predictedRange.start',
            isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('predictedRange.start', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => PredictionModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<PredictionModel> savePrediction(PredictionModel prediction) async {
    final docRef =
        await _predictionsCollection(prediction.oderId).add(prediction.toMap());
    return prediction.copyWith(id: docRef.id);
  }

  @override
  Future<void> savePredictions(List<PredictionModel> predictions) async {
    if (predictions.isEmpty) return;

    final batch = _firestore.batch();
    final userId = predictions.first.oderId;

    for (final prediction in predictions) {
      final docRef = _predictionsCollection(userId).doc();
      batch.set(docRef, prediction.toMap());
    }

    await batch.commit();
  }

  @override
  Future<void> deletePrediction(String userId, String predictionId) async {
    await _predictionsCollection(userId).doc(predictionId).delete();
  }

  @override
  Future<void> deletePredictionsByType(
      String userId, PredictionType type) async {
    final snapshot = await _predictionsCollection(userId)
        .where('type', isEqualTo: type.name)
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Future<void> clearFuturePredictions(String userId) async {
    final now = DateTime.now();
    final snapshot = await _predictionsCollection(userId)
        .where('predictedRange.start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Stream<List<PredictionModel>> watchPredictions(String userId) {
    return _predictionsCollection(userId)
        .orderBy('predictedRange.start', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PredictionModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<PredictionModel?> getNextPeriodPrediction(String userId) async {
    final now = DateTime.now();
    final snapshot = await _predictionsCollection(userId)
        .where('type', isEqualTo: PredictionType.period.name)
        .where('predictedRange.start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .orderBy('predictedRange.start', descending: false)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return PredictionModel.fromMap(doc.data(), doc.id);
  }

  @override
  Future<PredictionModel?> getNextFertilePrediction(String userId) async {
    final now = DateTime.now();
    final snapshot = await _predictionsCollection(userId)
        .where('type', isEqualTo: PredictionType.fertile.name)
        .where('predictedRange.start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .orderBy('predictedRange.start', descending: false)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return PredictionModel.fromMap(doc.data(), doc.id);
  }
}
