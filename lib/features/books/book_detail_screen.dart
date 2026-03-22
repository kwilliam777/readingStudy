import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../providers/providers.dart';
import '../../models/book.dart';
import '../../models/reading_log.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

class BookDetailScreen extends ConsumerWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(userBooksProvider);

    return booksAsync.when(
      data: (books) {
        final book = books.where((b) => b.id == bookId).firstOrNull;
        if (book == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Book not found')),
          );
        }
        return _BookDetailContent(book: book);
      },
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const AppLoadingWidget(message: 'Loading book...'),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: AppErrorWidget(message: e.toString()),
      ),
    );
  }
}

class _BookDetailContent extends ConsumerStatefulWidget {
  final Book book;

  const _BookDetailContent({required this.book});

  @override
  ConsumerState<_BookDetailContent> createState() =>
      _BookDetailContentState();
}

class _BookDetailContentState extends ConsumerState<_BookDetailContent> {
  Future<void> _showLogReadingDialog() async {
    final pagesController = TextEditingController();
    final notesController = TextEditingController();

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Log Reading Session',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              widget.book.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: pagesController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Pages read',
                hintText: 'How many pages did you read?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.menu_book),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Any thoughts or highlights?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.note),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final pages =
                      int.tryParse(pagesController.text.trim()) ?? 0;
                  if (pages <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please enter a valid page count')),
                    );
                    return;
                  }

                  final userId =
                      ref.read(authStateProvider).valueOrNull?.uid;
                  if (userId == null) return;

                  final logId = DateTime.now()
                      .millisecondsSinceEpoch
                      .toString();
                  final log = ReadingLog(
                    id: logId,
                    bookId: widget.book.id,
                    userId: userId,
                    pagesRead: pages,
                    date: DateTime.now(),
                    notes: notesController.text.trim().isNotEmpty
                        ? notesController.text.trim()
                        : null,
                  );

                  await ref
                      .read(readingLogRepositoryProvider)
                      .addReadingLog(userId, log);

                  // Update book progress
                  final newPagesRead = widget.book.pagesRead + pages;
                  await ref.read(bookRepositoryProvider).updateBookProgress(
                      userId, widget.book.id, newPagesRead);

                  if (context.mounted) Navigator.pop(context, true);
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reading session logged!')),
      );
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    final userId = ref.read(authStateProvider).valueOrNull?.uid;
    if (userId == null) return;

    final bookRepo = ref.read(bookRepositoryProvider);
    await bookRepo.addBook(
      userId,
      widget.book.copyWith(status: newStatus),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to ${_statusLabel(newStatus)}')),
      );
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'reading':
        return 'Reading';
      case 'completed':
        return 'Completed';
      case 'want_to_read':
        return 'Want to Read';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _deleteBook();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Text('Remove from Library',
                    style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book cover + info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cover image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 120,
                    height: 180,
                    child: book.coverImageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: book.coverImageUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.book, size: 40),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.book, size: 40),
                            ),
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.book, size: 40),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                // Book info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      if (book.publisher.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          book.publisher,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                      if (book.totalPages > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${book.totalPages} pages',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                      const SizedBox(height: 12),
                      // Status chip
                      Chip(
                        label: Text(_statusLabel(book.status)),
                        backgroundColor:
                            _statusColor(book.status).withOpacity(0.1),
                        labelStyle:
                            TextStyle(color: _statusColor(book.status)),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Progress section
            if (book.totalPages > 0) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reading Progress',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: book.progressPercent,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: Colors.grey[200],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${book.pagesRead} / ${book.totalPages} pages',
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            '${(book.progressPercent * 100).toStringAsFixed(0)}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _showLogReadingDialog,
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Log Reading'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _showStatusPicker();
                    },
                    child: const Text('Change Status'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text('Change Status',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.bookmark_outline,
                  color: _statusColor('want_to_read')),
              title: const Text('Want to Read'),
              trailing: widget.book.status == 'want_to_read'
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                Navigator.pop(context);
                _updateStatus('want_to_read');
              },
            ),
            ListTile(
              leading: Icon(Icons.auto_stories,
                  color: _statusColor('reading')),
              title: const Text('Reading'),
              trailing: widget.book.status == 'reading'
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                Navigator.pop(context);
                _updateStatus('reading');
              },
            ),
            ListTile(
              leading: Icon(Icons.check_circle_outline,
                  color: _statusColor('completed')),
              title: const Text('Completed'),
              trailing: widget.book.status == 'completed'
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                Navigator.pop(context);
                _updateStatus('completed');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'reading':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'want_to_read':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Future<void> _deleteBook() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Book'),
        content: Text(
            'Remove "${widget.book.title}" from your library? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final userId = ref.read(authStateProvider).valueOrNull?.uid;
      if (userId == null) return;

      await ref
          .read(bookRepositoryProvider)
          .removeBook(userId, widget.book.id);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book removed from library')),
        );
      }
    }
  }
}
