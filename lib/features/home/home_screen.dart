import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../providers/providers.dart';
import '../../repositories/reading_log_repository.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../models/book.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(currentUserProfileProvider);
    final readingStats = ref.watch(readingStatsProvider);
    final currentlyReading = ref.watch(currentlyReadingBooksProvider);

    return Scaffold(
      appBar: AppBar(
        title: userProfile.when(
          data: (profile) => Text(
            'Hello, ${profile?.displayName.split(' ').first ?? 'Reader'} 👋',
          ),
          loading: () => const Text('My Reading Dashboard'),
          error: (_, __) => const Text('My Reading Dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reading Dashboard Summary
            _buildDashboardCard(context, readingStats),
            const SizedBox(height: 24),

            // Currently Reading Section
            Text(
              'Currently Reading',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildCurrentlyReading(context, currentlyReading),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/book-search'),
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
      ),
    );
  }

  Widget _buildDashboardCard(
      BuildContext context, AsyncValue<ReadingStats> statsAsync) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: statsAsync.when(
          data: (stats) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                  context, 'Books Read', '${stats.totalBooksCompleted}', 'Total'),
              _buildStatItem(
                  context, 'Current Streak', '${stats.currentStreak}', 'Days'),
              _buildStatItem(context, 'Pages Read',
                  _formatNumber(stats.totalPagesRead), 'Total'),
            ],
          ),
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (_, __) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(context, 'Books Read', '0', 'Total'),
              _buildStatItem(context, 'Current Streak', '0', 'Days'),
              _buildStatItem(context, 'Pages Read', '0', 'Total'),
            ],
          ),
        ),
      ),
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}k';
    }
    return '$n';
  }

  Widget _buildStatItem(
      BuildContext context, String title, String value, String subtitle) {
    return Column(
      children: [
        Text(value,
            style: Theme.of(context)
                .textTheme
                .displayLarge
                ?.copyWith(fontSize: 28)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildCurrentlyReading(
      BuildContext context, AsyncValue<List<Book>> booksAsync) {
    return booksAsync.when(
      data: (books) {
        if (books.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.book_outlined,
            title: 'No books yet',
            subtitle: 'Tap "Add Book" to start tracking your reading!',
          );
        }

        return SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return GestureDetector(
                onTap: () => context.push('/book/${book.id}'),
                child: Container(
                  width: 150,
                  margin: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: book.coverImageUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: book.coverImageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  placeholder: (_, __) => Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                        child: Icon(Icons.book,
                                            size: 40, color: Colors.grey)),
                                  ),
                                  errorWidget: (_, __, ___) => Container(
                                    color: Colors.grey[300],
                                    child: const Center(
                                        child: Icon(Icons.book,
                                            size: 40, color: Colors.grey)),
                                  ),
                                )
                              : Container(
                                  color: Colors.grey[300],
                                  child: const Center(
                                      child: Icon(Icons.book,
                                          size: 40, color: Colors.grey)),
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      // Progress bar
                      if (book.totalPages > 0)
                        Column(
                          children: [
                            LinearProgressIndicator(
                              value: book.progressPercent,
                              backgroundColor: Colors.grey[300],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${book.pagesRead} / ${book.totalPages} pages',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => AppErrorWidget(message: e.toString()),
    );
  }
}
