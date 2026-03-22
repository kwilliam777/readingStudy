import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
  final DateTime joinedAt;
  final int totalBooksRead;
  final int currentStreak;

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl = '',
    required this.joinedAt,
    this.totalBooksRead = 0,
    this.currentStreak = 0,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String? ?? '',
      displayName: json['displayName'] as String? ?? 'Anonymous',
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String? ?? '',
      joinedAt: json['joinedAt'] is Timestamp
          ? (json['joinedAt'] as Timestamp).toDate()
          : DateTime.now(),
      totalBooksRead: json['totalBooksRead'] as int? ?? 0,
      currentStreak: json['currentStreak'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'joinedAt': Timestamp.fromDate(joinedAt),
      'totalBooksRead': totalBooksRead,
      'currentStreak': currentStreak,
    };
  }

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? photoUrl,
    int? totalBooksRead,
    int? currentStreak,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      joinedAt: joinedAt,
      totalBooksRead: totalBooksRead ?? this.totalBooksRead,
      currentStreak: currentStreak ?? this.currentStreak,
    );
  }
}
