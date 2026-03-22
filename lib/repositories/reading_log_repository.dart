import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reading_log.dart';

class ReadingStats {
  final int totalPagesRead;
  final int totalBooksCompleted;
  final int currentStreak;
  final Map<DateTime, int> dailyPages; // for heatmap

  const ReadingStats({
    this.totalPagesRead = 0,
    this.totalBooksCompleted = 0,
    this.currentStreak = 0,
    this.dailyPages = const {},
  });
}

class ReadingLogRepository {
  final FirebaseFirestore _firestore;

  ReadingLogRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _logsRef(String userId) =>
      _firestore.collection('users/$userId/readingLogs');

  /// Log a reading session.
  Future<void> addReadingLog(String userId, ReadingLog log) async {
    await _logsRef(userId).doc(log.id).set(log.toJson());
  }

  /// Get all reading logs for a user.
  Stream<List<ReadingLog>> watchReadingLogs(String userId) {
    return _logsRef(userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReadingLog.fromJson(doc.data()))
            .toList());
  }

  /// Get reading logs for a specific book.
  Stream<List<ReadingLog>> watchReadingLogsForBook(
      String userId, String bookId) {
    return _logsRef(userId)
        .where('bookId', isEqualTo: bookId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReadingLog.fromJson(doc.data()))
            .toList());
  }

  /// Get reading logs within a date range.
  Future<List<ReadingLog>> getLogsByDateRange(
      String userId, DateTime start, DateTime end) async {
    final snapshot = await _logsRef(userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => ReadingLog.fromJson(doc.data()))
        .toList();
  }

  /// Calculate reading statistics.
  Future<ReadingStats> getReadingStats(String userId) async {
    // Get all logs
    final snapshot =
        await _logsRef(userId).orderBy('date', descending: true).get();
    final logs =
        snapshot.docs.map((doc) => ReadingLog.fromJson(doc.data())).toList();

    if (logs.isEmpty) {
      return const ReadingStats();
    }

    // Total pages
    int totalPages = 0;
    final Map<DateTime, int> dailyPages = {};

    for (final log in logs) {
      totalPages += log.pagesRead;
      final dayKey =
          DateTime(log.date.year, log.date.month, log.date.day);
      dailyPages[dayKey] = (dailyPages[dayKey] ?? 0) + log.pagesRead;
    }

    // Calculate streak
    int streak = 0;
    DateTime checkDate = DateTime.now();
    checkDate = DateTime(checkDate.year, checkDate.month, checkDate.day);

    // Check if the user read today
    if (!dailyPages.containsKey(checkDate)) {
      // Check yesterday — they might not have read yet today
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    while (dailyPages.containsKey(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return ReadingStats(
      totalPagesRead: totalPages,
      currentStreak: streak,
      dailyPages: dailyPages,
    );
  }

  /// Delete a reading log entry.
  Future<void> deleteReadingLog(String userId, String logId) async {
    await _logsRef(userId).doc(logId).delete();
  }
}
