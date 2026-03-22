import 'package:dio/dio.dart';
import '../models/book.dart';
import '../core/env_config.dart';

class BookApiService {
  final Dio _dio = Dio();

  /// Search books using the configured API.
  Future<List<Book>> searchBooks(String query) async {
    if (query.trim().isEmpty) return [];

    if (EnvConfig.useGoogleBooks) {
      return _searchGoogleBooks(query);
    } else {
      return _searchNaverBooks(query);
    }
  }

  /// Search using Google Books API (free, no API key required).
  Future<List<Book>> _searchGoogleBooks(String query) async {
    try {
      final response = await _dio.get(
        'https://www.googleapis.com/books/v1/volumes',
        queryParameters: {
          'q': query,
          'maxResults': 20,
          'printType': 'books',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> items = response.data['items'] ?? [];
        return items.map((json) => Book.fromGoogleBooksJson(json)).toList();
      } else {
        throw Exception('Failed to search books: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  /// Search using Naver Books API (requires API key).
  Future<List<Book>> _searchNaverBooks(String query) async {
    if (EnvConfig.naverClientId.isEmpty) {
      throw Exception(
          'Naver API credentials not configured. Use --dart-define or switch to Google Books.');
    }

    try {
      final response = await _dio.get(
        'https://openapi.naver.com/v1/search/book.json',
        queryParameters: {'query': query, 'display': 20},
        options: Options(
          headers: {
            'X-Naver-Client-Id': EnvConfig.naverClientId,
            'X-Naver-Client-Secret': EnvConfig.naverClientSecret,
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> items = response.data['items'] ?? [];
        return items.map((json) => Book.fromNaverJson(json)).toList();
      } else {
        throw Exception('Failed to search books: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  /// Get a book by ISBN using the configured API.
  Future<Book?> getBookByIsbn(String isbn) async {
    final books = await searchBooks(isbn);
    if (books.isNotEmpty) {
      return books.first;
    }
    return null;
  }
}
