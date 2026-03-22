import 'package:cloud_firestore/cloud_firestore.dart';

class GroupPost {
  final String id;
  final String groupId;
  final String authorId;
  final String authorName;
  final String authorPhotoUrl;
  final String content;
  final DateTime createdAt;
  final int likesCount;

  const GroupPost({
    required this.id,
    required this.groupId,
    required this.authorId,
    this.authorName = 'Anonymous',
    this.authorPhotoUrl = '',
    required this.content,
    required this.createdAt,
    this.likesCount = 0,
  });

  factory GroupPost.fromJson(Map<String, dynamic> json) {
    return GroupPost(
      id: json['id'] as String? ?? '',
      groupId: json['groupId'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Anonymous',
      authorPhotoUrl: json['authorPhotoUrl'] as String? ?? '',
      content: json['content'] as String? ?? '',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      likesCount: json['likesCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'likesCount': likesCount,
    };
  }
}
