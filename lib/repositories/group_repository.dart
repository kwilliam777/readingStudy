import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/study_group.dart';
import '../models/group_post.dart';

class GroupRepository {
  final FirebaseFirestore _firestore;

  GroupRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _groupsRef =>
      _firestore.collection('groups');

  CollectionReference<Map<String, dynamic>> _postsRef(String groupId) =>
      _firestore.collection('groups/$groupId/posts');

  // ── Group CRUD ──

  /// Create a new study group.
  Future<void> createGroup(StudyGroup group) async {
    await _groupsRef.doc(group.id).set(group.toJson());
  }

  /// Get all public groups (for explore tab).
  Stream<List<StudyGroup>> watchAllGroups() {
    return _groupsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StudyGroup.fromJson(doc.data()))
            .toList());
  }

  /// Get groups the user belongs to.
  Stream<List<StudyGroup>> watchUserGroups(String userId) {
    return _groupsRef
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StudyGroup.fromJson(doc.data()))
            .toList());
  }

  /// Get a single group by ID.
  Future<StudyGroup?> getGroup(String groupId) async {
    final doc = await _groupsRef.doc(groupId).get();
    if (!doc.exists || doc.data() == null) return null;
    return StudyGroup.fromJson(doc.data()!);
  }

  /// Stream a single group.
  Stream<StudyGroup?> watchGroup(String groupId) {
    return _groupsRef.doc(groupId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return StudyGroup.fromJson(doc.data()!);
    });
  }

  /// Join a group.
  Future<void> joinGroup(String groupId, String userId) async {
    await _groupsRef.doc(groupId).update({
      'memberIds': FieldValue.arrayUnion([userId]),
    });
  }

  /// Leave a group.
  Future<void> leaveGroup(String groupId, String userId) async {
    await _groupsRef.doc(groupId).update({
      'memberIds': FieldValue.arrayRemove([userId]),
    });
  }

  /// Delete a group (only by creator).
  Future<void> deleteGroup(String groupId) async {
    // Delete all posts first
    final postsSnapshot = await _postsRef(groupId).get();
    for (final doc in postsSnapshot.docs) {
      await doc.reference.delete();
    }
    await _groupsRef.doc(groupId).delete();
  }

  // ── Posts CRUD ──

  /// Add a post to a group.
  Future<void> addPost(GroupPost post) async {
    await _postsRef(post.groupId).doc(post.id).set(post.toJson());
  }

  /// Get posts for a group.
  Stream<List<GroupPost>> watchGroupPosts(String groupId) {
    return _postsRef(groupId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GroupPost.fromJson(doc.data()))
            .toList());
  }

  /// Delete a post.
  Future<void> deletePost(String groupId, String postId) async {
    await _postsRef(groupId).doc(postId).delete();
  }
}
