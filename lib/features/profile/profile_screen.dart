import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../providers/providers.dart';
import '../../repositories/reading_log_repository.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../models/book.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(currentUserProfileProvider);
    final userBooks = ref.watch(userBooksProvider);
    final readingStats = ref.watch(readingStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Profile Header
            userProfile.when(
              data: (profile) {
                if (profile == null) {
                  return _buildProfileHeader(context, null, null, null);
                }
                return _buildProfileHeader(
                  context,
                  profile.displayName,
                  profile.email,
                  profile.photoUrl,
                );
              },
              loading: () => const AppLoadingWidget(),
              error: (_, __) =>
                  _buildProfileHeader(context, 'Error', '', null),
            ),

            const SizedBox(height: 32),

            // Reading Stats Card
            readingStats.when(
              data: (stats) => _buildReadingHeatmap(context, stats),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 24),

            // My Library
            _buildSectionTitle(context, 'My Library'),
            userBooks.when(
              data: (books) {
                if (books.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: EmptyStateWidget(
                      icon: Icons.library_books_outlined,
                      title: 'No books yet',
                      subtitle: 'Search and add books to build your library!',
                      actionLabel: 'Search Books',
                      onAction: () => context.push('/book-search'),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return ListTile(
                      leading: SizedBox(
                        width: 40,
                        height: 56,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: book.coverImageUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: book.coverImageUrl,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Container(
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.book, size: 20),
                                  ),
                                )
                              : Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.book, size: 20),
                                ),
                        ),
                      ),
                      title: Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: _buildStatusChip(context, book),
                      onTap: () => context.push('/book/${book.id}'),
                    );
                  },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    String? displayName,
    String? email,
    String? photoUrl,
  ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.grey[300],
          backgroundImage:
              photoUrl != null && photoUrl.isNotEmpty
                  ? CachedNetworkImageProvider(photoUrl)
                  : null,
          child: photoUrl == null || photoUrl.isEmpty
              ? const Icon(Icons.person, size: 50, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          displayName ?? 'Reader',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (email != null && email.isNotEmpty)
          Text(
            email,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
      ],
    );
  }

  Widget _buildReadingHeatmap(BuildContext context, ReadingStats stats) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reading Activity',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            // Mini heatmap grid (last 12 weeks)
            SizedBox(
              height: 80,
              child: _buildHeatmapGrid(context, stats.dailyPages),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMiniStat(
                    context, '${stats.totalPagesRead}', 'Total Pages'),
                _buildMiniStat(
                    context, '${stats.currentStreak}', 'Day Streak'),
                _buildMiniStat(context, '${stats.dailyPages.length}',
                    'Active Days'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeatmapGrid(
      BuildContext context, Map<DateTime, int> dailyPages) {
    final today = DateTime.now();
    final startDate = today.subtract(const Duration(days: 83)); // ~12 weeks

    return GridView.builder(
      scrollDirection: Axis.horizontal,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: 84,
      itemBuilder: (context, index) {
        final day = startDate.add(Duration(days: index));
        final dayKey = DateTime(day.year, day.month, day.day);
        final pages = dailyPages[dayKey] ?? 0;

        return Container(
          decoration: BoxDecoration(
            color: _heatmapColor(context, pages),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }

  Color _heatmapColor(BuildContext context, int pages) {
    final primary = Theme.of(context).colorScheme.primary;
    if (pages == 0) return Colors.grey[200]!;
    if (pages < 10) return primary.withOpacity(0.2);
    if (pages < 30) return primary.withOpacity(0.4);
    if (pages < 60) return primary.withOpacity(0.7);
    return primary;
  }

  Widget _buildMiniStat(
      BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context, Book book) {
    String label;
    Color color;
    switch (book.status) {
      case 'reading':
        label = 'Reading';
        color = Colors.blue;
        break;
      case 'completed':
        label = 'Done';
        color = Colors.green;
        break;
      default:
        label = 'To Read';
        color = Colors.orange;
    }
    return Chip(
      label: Text(label, style: TextStyle(fontSize: 11, color: color)),
      backgroundColor: color.withOpacity(0.1),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style:
              Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
        ),
      ),
    );
  }
}
