import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';

class BookRepository {
  final FirebaseFirestore _firestore;

  BookRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _booksRef(String userId) =>
      _firestore.collection('users/$userId/books');

  /// Add a book to user's library.
  Future<void> addBook(String userId, Book book) async {
    await _booksRef(userId).doc(book.id).set(book.toJson());
  }

  /// Get all books for a user.
  Future<List<Book>> getUserBooks(String userId) async {
    final snapshot =
        await _booksRef(userId).orderBy('addedAt', descending: true).get();
    return snapshot.docs
        .map((doc) => Book.fromJson(doc.data()))
        .toList();
  }

  /// Stream of user's books.
  Stream<List<Book>> watchUserBooks(String userId) {
    return _booksRef(userId)
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Book.fromJson(doc.data())).toList());
  }

  /// Get books by status (reading, completed, want_to_read).
  Stream<List<Book>> watchBooksByStatus(String userId, String status) {
    return _booksRef(userId)
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Book.fromJson(doc.data())).toList());
  }

  /// Update book progress.
  Future<void> updateBookProgress(
      String userId, String bookId, int pagesRead) async {
    final updates = <String, dynamic>{'pagesRead': pagesRead};

    // Get current book to check if completed
    final doc = await _booksRef(userId).doc(bookId).get();
    if (doc.exists) {
      final book = Book.fromJson(doc.data()!);
      if (pagesRead >= book.totalPages && book.totalPages > 0) {
        updates['status'] = 'completed';
        updates['completedAt'] = Timestamp.fromDate(DateTime.now());
      } else if (pagesRead > 0) {
        updates['status'] = 'reading';
      }
    }

    await _booksRef(userId).doc(bookId).update(updates);
  }

  /// Remove a book from user's library.
  Future<void> removeBook(String userId, String bookId) async {
    await _booksRef(userId).doc(bookId).delete();
  }

  /// Get count of completed books.
  Future<int> getCompletedBooksCount(String userId) async {
    final snapshot = await _booksRef(userId)
        .where('status', isEqualTo: 'completed')
        .count()
        .get();
    return snapshot.count ?? 0;
  }
}
