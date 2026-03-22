import 'package:cloud_firestore/cloud_firestore.dart';

class ReadingLog {
  final String id;
  final String bookId;
  final String userId;
  final int pagesRead;
  final DateTime date;
  final String? notes;
  final int durationMinutes;

  const ReadingLog({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.pagesRead,
    required this.date,
    this.notes,
    this.durationMinutes = 0,
  });

  factory ReadingLog.fromJson(Map<String, dynamic> json) {
    return ReadingLog(
      id: json['id'] as String? ?? '',
      bookId: json['bookId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      pagesRead: json['pagesRead'] as int? ?? 0,
      date: json['date'] is Timestamp
          ? (json['date'] as Timestamp).toDate()
          : DateTime.now(),
      notes: json['notes'] as String?,
      durationMinutes: json['durationMinutes'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'userId': userId,
      'pagesRead': pagesRead,
      'date': Timestamp.fromDate(date),
      'notes': notes,
      'durationMinutes': durationMinutes,
    };
  }
}
