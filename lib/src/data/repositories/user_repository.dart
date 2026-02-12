import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cycleapp/src/data/models/user_model.dart';

/// Abstract interface for user data operations
abstract class IUserRepository {
  /// Get user by ID
  Future<UserModel?> getUser(String userId);

  /// Create a new user
  Future<void> createUser(UserModel user);

  /// Update user data
  Future<void> updateUser(UserModel user);

  /// Update user's cycle settings
  Future<void> updateCycleSettings(String userId, CycleSettings settings);

  /// Update user's notification preferences
  Future<void> updateNotificationPreferences(
      String userId, NotificationPreferences preferences);

  /// Update user's FCM token
  Future<void> updateFcmToken(String userId, String token);

  /// Mark onboarding as completed
  Future<void> completeOnboarding(String userId);

  /// Stream user data for real-time updates
  Stream<UserModel?> watchUser(String userId);

  /// Delete user account and all associated data
  Future<void> deleteUser(String userId);
}

/// Firestore implementation of IUserRepository
class FirestoreUserRepository implements IUserRepository {
  final FirebaseFirestore _firestore;

  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  @override
  Future<UserModel?> getUser(String userId) async {
    final doc = await _usersCollection.doc(userId).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<void> createUser(UserModel user) async {
    await _usersCollection.doc(user.uid).set(user.toMap());
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _usersCollection.doc(user.uid).update(user.toMap());
  }

  @override
  Future<void> updateCycleSettings(String userId, CycleSettings settings) async {
    await _usersCollection.doc(userId).set({
      'cycleSettings': settings.toMap(),
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateNotificationPreferences(
      String userId, NotificationPreferences preferences) async {
    await _usersCollection.doc(userId).set({
      'notificationPreferences': preferences.toMap(),
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateFcmToken(String userId, String token) async {
    await _usersCollection.doc(userId).set({
      'fcmToken': token,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> completeOnboarding(String userId) async {
    await _usersCollection.doc(userId).set({
      'onboardingCompleted': true,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  @override
  Stream<UserModel?> watchUser(String userId) {
    return _usersCollection.doc(userId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data()!, doc.id);
    });
  }

  @override
  Future<void> deleteUser(String userId) async {
    // Delete all subcollections first
    final batch = _firestore.batch();

    // Delete cycles
    final cycles =
        await _usersCollection.doc(userId).collection('cycles').get();
    for (final doc in cycles.docs) {
      batch.delete(doc.reference);
    }

    // Delete daily logs
    final logs =
        await _usersCollection.doc(userId).collection('dailyLogs').get();
    for (final doc in logs.docs) {
      batch.delete(doc.reference);
    }

    // Delete predictions
    final predictions =
        await _usersCollection.doc(userId).collection('predictions').get();
    for (final doc in predictions.docs) {
      batch.delete(doc.reference);
    }

    // Commit subcollection deletions
    await batch.commit();

    // Delete user document
    await _usersCollection.doc(userId).delete();
  }
}
