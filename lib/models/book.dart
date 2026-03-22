import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String coverImageUrl;
  final String publisher;
  final String isbn;
  final int totalPages;
  final int pagesRead;
  final String status; // 'reading', 'completed', 'want_to_read'
  final DateTime addedAt;
  final DateTime? completedAt;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.coverImageUrl = '',
    this.publisher = '',
    this.isbn = '',
    this.totalPages = 0,
    this.pagesRead = 0,
    this.status = 'want_to_read',
    required this.addedAt,
    this.completedAt,
  });

  double get progressPercent =>
      totalPages > 0 ? (pagesRead / totalPages).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => status == 'completed';
  bool get isReading => status == 'reading';

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Unknown Title',
      author: json['author'] as String? ?? 'Unknown Author',
      coverImageUrl: json['coverImageUrl'] as String? ?? '',
      publisher: json['publisher'] as String? ?? '',
      isbn: json['isbn'] as String? ?? '',
      totalPages: json['totalPages'] as int? ?? 0,
      pagesRead: json['pagesRead'] as int? ?? 0,
      status: json['status'] as String? ?? 'want_to_read',
      addedAt: json['addedAt'] is Timestamp
          ? (json['addedAt'] as Timestamp).toDate()
          : DateTime.now(),
      completedAt: json['completedAt'] is Timestamp
          ? (json['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'coverImageUrl': coverImageUrl,
      'publisher': publisher,
      'isbn': isbn,
      'totalPages': totalPages,
      'pagesRead': pagesRead,
      'status': status,
      'addedAt': Timestamp.fromDate(addedAt),
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  Book copyWith({
    String? title,
    String? author,
    String? coverImageUrl,
    String? publisher,
    String? isbn,
    int? totalPages,
    int? pagesRead,
    String? status,
    DateTime? completedAt,
  }) {
    return Book(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      publisher: publisher ?? this.publisher,
      isbn: isbn ?? this.isbn,
      totalPages: totalPages ?? this.totalPages,
      pagesRead: pagesRead ?? this.pagesRead,
      status: status ?? this.status,
      addedAt: addedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  /// Create a Book from a Google Books API response item.
  factory Book.fromGoogleBooksJson(Map<String, dynamic> json) {
    final volumeInfo = json['volumeInfo'] as Map<String, dynamic>? ?? {};
    final imageLinks = volumeInfo['imageLinks'] as Map<String, dynamic>?;
    final industryIds =
        volumeInfo['industryIdentifiers'] as List<dynamic>? ?? [];
    String isbn = '';
    for (final id in industryIds) {
      if (id['type'] == 'ISBN_13') {
        isbn = id['identifier'] as String? ?? '';
        break;
      } else if (id['type'] == 'ISBN_10') {
        isbn = id['identifier'] as String? ?? '';
      }
    }

    return Book(
      id: json['id'] as String? ?? '',
      title: volumeInfo['title'] as String? ?? 'Unknown Title',
      author: (volumeInfo['authors'] as List<dynamic>?)?.join(', ') ??
          'Unknown Author',
      coverImageUrl: imageLinks?['thumbnail'] as String? ?? '',
      publisher: volumeInfo['publisher'] as String? ?? '',
      isbn: isbn,
      totalPages: volumeInfo['pageCount'] as int? ?? 0,
      addedAt: DateTime.now(),
    );
  }

  /// Create a Book from a Naver Books API response item.
  factory Book.fromNaverJson(Map<String, dynamic> json) {
    return Book(
      id: json['isbn'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? 'Unknown Title',
      author: json['author'] as String? ?? 'Unknown Author',
      coverImageUrl: json['image'] as String? ?? '',
      publisher: json['publisher'] as String? ?? '',
      isbn: json['isbn'] as String? ?? '',
      totalPages: 0,
      addedAt: DateTime.now(),
    );
  }
}
