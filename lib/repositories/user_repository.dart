import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  /// Create a new user profile on first login.
  Future<void> createUserProfile(UserProfile profile) async {
    await _usersRef.doc(profile.uid).set(profile.toJson());
  }

  /// Get user profile by UID.
  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserProfile.fromJson(doc.data()!);
  }

  /// Stream of user profile changes.
  Stream<UserProfile?> watchUserProfile(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserProfile.fromJson(doc.data()!);
    });
  }

  /// Update user profile fields.
  Future<void> updateUserProfile(
      String uid, Map<String, dynamic> updates) async {
    await _usersRef.doc(uid).update(updates);
  }

  /// Delete user profile and all associated data.
  Future<void> deleteUserProfile(String uid) async {
    // Delete user's books
    final booksSnapshot =
        await _firestore.collection('users/$uid/books').get();
    for (final doc in booksSnapshot.docs) {
      await doc.reference.delete();
    }

    // Delete user's reading logs
    final logsSnapshot =
        await _firestore.collection('users/$uid/readingLogs').get();
    for (final doc in logsSnapshot.docs) {
      await doc.reference.delete();
    }

    // Delete user profile
    await _usersRef.doc(uid).delete();
  }
}
