import 'package:cloud_firestore/cloud_firestore.dart';

class StudyGroup {
  final String id;
  final String name;
  final String description;
  final String bookTitle;
  final String bookCoverUrl;
  final String createdBy;
  final List<String> memberIds;
  final int maxMembers;
  final DateTime createdAt;
  final String category;

  const StudyGroup({
    required this.id,
    required this.name,
    this.description = '',
    this.bookTitle = '',
    this.bookCoverUrl = '',
    required this.createdBy,
    this.memberIds = const [],
    this.maxMembers = 20,
    required this.createdAt,
    this.category = 'General',
  });

  int get memberCount => memberIds.length;
  bool get isFull => memberCount >= maxMembers;

  bool isMember(String userId) => memberIds.contains(userId);

  factory StudyGroup.fromJson(Map<String, dynamic> json) {
    return StudyGroup(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Group',
      description: json['description'] as String? ?? '',
      bookTitle: json['bookTitle'] as String? ?? '',
      bookCoverUrl: json['bookCoverUrl'] as String? ?? '',
      createdBy: json['createdBy'] as String? ?? '',
      memberIds: List<String>.from(json['memberIds'] ?? []),
      maxMembers: json['maxMembers'] as int? ?? 20,
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      category: json['category'] as String? ?? 'General',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'bookTitle': bookTitle,
      'bookCoverUrl': bookCoverUrl,
      'createdBy': createdBy,
      'memberIds': memberIds,
      'maxMembers': maxMembers,
      'createdAt': Timestamp.fromDate(createdAt),
      'category': category,
    };
  }

  StudyGroup copyWith({
    String? name,
    String? description,
    String? bookTitle,
    String? bookCoverUrl,
    List<String>? memberIds,
    int? maxMembers,
    String? category,
  }) {
    return StudyGroup(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      bookTitle: bookTitle ?? this.bookTitle,
      bookCoverUrl: bookCoverUrl ?? this.bookCoverUrl,
      createdBy: createdBy,
      memberIds: memberIds ?? this.memberIds,
      maxMembers: maxMembers ?? this.maxMembers,
      createdAt: createdAt,
      category: category ?? this.category,
    );
  }
}
