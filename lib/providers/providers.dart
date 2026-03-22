import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/book_repository.dart';
import '../repositories/reading_log_repository.dart';
import '../repositories/group_repository.dart';
import '../models/user_profile.dart';
import '../models/book.dart' as app_models;
import '../models/study_group.dart';
import '../services/book_api_service.dart';

// ── Firebase Instances ──

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// ── Repositories ──

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(firebaseAuthProvider));
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.watch(firestoreProvider));
});

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository(ref.watch(firestoreProvider));
});

final readingLogRepositoryProvider = Provider<ReadingLogRepository>((ref) {
  return ReadingLogRepository(ref.watch(firestoreProvider));
});

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepository(ref.watch(firestoreProvider));
});

// ── Services ──

final bookApiServiceProvider = Provider<BookApiService>((ref) {
  return BookApiService();
});

// ── Auth State ──

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// ── Current User Profile ──

final currentUserProfileProvider = StreamProvider<UserProfile?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.watch(userRepositoryProvider).watchUserProfile(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

// ── User's Books ──

final userBooksProvider = StreamProvider<List<app_models.Book>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(bookRepositoryProvider).watchUserBooks(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

final currentlyReadingBooksProvider =
    StreamProvider<List<app_models.Book>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref
          .watch(bookRepositoryProvider)
          .watchBooksByStatus(user.uid, 'reading');
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

// ── Reading Stats ──

final readingStatsProvider = FutureProvider<ReadingStats>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return const ReadingStats();
      return ref
          .watch(readingLogRepositoryProvider)
          .getReadingStats(user.uid);
    },
    loading: () async => const ReadingStats(),
    error: (_, __) async => const ReadingStats(),
  );
});

// ── Groups ──

final exploreGroupsProvider = StreamProvider<List<StudyGroup>>((ref) {
  return ref.watch(groupRepositoryProvider).watchAllGroups();
});

final myGroupsProvider = StreamProvider<List<StudyGroup>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(groupRepositoryProvider).watchUserGroups(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});
