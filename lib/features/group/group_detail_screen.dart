import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/providers.dart';
import '../../models/study_group.dart';
import '../../models/group_post.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

class GroupDetailScreen extends ConsumerStatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  ConsumerState<GroupDetailScreen> createState() =>
      _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  final _postController = TextEditingController();

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupRepo = ref.watch(groupRepositoryProvider);
    final currentUserId = ref.watch(authStateProvider).valueOrNull?.uid;

    return StreamBuilder<StudyGroup?>(
      stream: groupRepo.watchGroup(widget.groupId),
      builder: (context, groupSnapshot) {
        if (groupSnapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const AppLoadingWidget(message: 'Loading group...'),
          );
        }

        final group = groupSnapshot.data;
        if (group == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Group not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(group.name),
            actions: [
              if (currentUserId != null && group.isMember(currentUserId))
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'leave') {
                      await _leaveGroup(group, currentUserId);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'leave',
                      child: Text('Leave Group',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
            ],
          ),
          body: Column(
            children: [
              // Group info header
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withOpacity(0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (group.bookTitle.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.menu_book, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              group.bookTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.group, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${group.memberCount}/${group.maxMembers} members',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.label, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          group.category,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (group.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        group.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),

              // Posts feed
              Expanded(
                child: StreamBuilder<List<GroupPost>>(
                  stream: groupRepo.watchGroupPosts(widget.groupId),
                  builder: (context, postsSnapshot) {
                    if (postsSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const AppLoadingWidget();
                    }

                    final posts = postsSnapshot.data ?? [];

                    if (posts.isEmpty) {
                      return const EmptyStateWidget(
                        icon: Icons.forum_outlined,
                        title: 'No posts yet',
                        subtitle: 'Start the conversation!',
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .primaryContainer,
                                      child: Text(
                                        post.authorName.isNotEmpty
                                            ? post.authorName[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            post.authorName,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          Text(
                                            _formatTimeAgo(post.createdAt),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (post.authorId == currentUserId)
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            size: 18),
                                        onPressed: () async {
                                          await groupRepo.deletePost(
                                              widget.groupId, post.id);
                                        },
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(post.content),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Post input area
              if (currentUserId != null && group.isMember(currentUserId))
                Container(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    MediaQuery.of(context).padding.bottom + 8,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _postController,
                          decoration: InputDecoration(
                            hintText: 'Share your thoughts...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            isDense: true,
                          ),
                          maxLines: 3,
                          minLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () => _submitPost(currentUserId),
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitPost(String userId) async {
    final content = _postController.text.trim();
    if (content.isEmpty) return;

    final userProfile = ref.read(currentUserProfileProvider).valueOrNull;

    final post = GroupPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      groupId: widget.groupId,
      authorId: userId,
      authorName: userProfile?.displayName ?? 'Anonymous',
      authorPhotoUrl: userProfile?.photoUrl ?? '',
      content: content,
      createdAt: DateTime.now(),
    );

    await ref.read(groupRepositoryProvider).addPost(post);
    _postController.clear();
  }

  Future<void> _leaveGroup(StudyGroup group, String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Group'),
        content:
            Text('Are you sure you want to leave "${group.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref
          .read(groupRepositoryProvider)
          .leaveGroup(group.id, userId);
      if (mounted) Navigator.pop(context);
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
  }
}
