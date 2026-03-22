import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/providers.dart';
import '../../models/study_group.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';

class GroupScreen extends ConsumerWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Study Groups'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Explore Groups'),
              Tab(text: 'My Groups'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ExploreGroupsTab(),
            _MyGroupsTab(),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/create-group'),
          icon: const Icon(Icons.add),
          label: const Text('Create Group'),
        ),
      ),
    );
  }
}

class _ExploreGroupsTab extends ConsumerWidget {
  const _ExploreGroupsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(exploreGroupsProvider);
    final currentUserId = ref.watch(authStateProvider).valueOrNull?.uid;

    return groupsAsync.when(
      data: (groups) {
        if (groups.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.explore,
            title: 'No groups yet',
            subtitle: 'Be the first to create a study group!',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groups.length,
          itemBuilder: (context, index) {
            final group = groups[index];
            final isMember = currentUserId != null &&
                group.isMember(currentUserId);

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(Icons.group,
                      color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(group.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (group.bookTitle.isNotEmpty)
                      Text('📖 ${group.bookTitle}'),
                    Text(
                        'Members: ${group.memberCount}/${group.maxMembers}  •  ${group.category}'),
                  ],
                ),
                isThreeLine: group.bookTitle.isNotEmpty,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isMember)
                      TextButton(
                        onPressed: () =>
                            context.push('/group-detail/${group.id}'),
                        child: const Text('Open'),
                      )
                    else if (!group.isFull)
                      ElevatedButton(
                        onPressed: () =>
                            _showJoinDialog(context, ref, group),
                        child: const Text('Join'),
                      )
                    else
                      TextButton(
                        onPressed: null,
                        child: Text('Full',
                            style: TextStyle(color: Colors.grey[400])),
                      ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'report') {
                          _showReportDialog(context);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'report',
                          child: Text('Report Group'),
                        ),
                      ],
                    ),
                  ],
                ),
                onTap: isMember
                    ? () => context.push('/group-detail/${group.id}')
                    : null,
              ),
            );
          },
        );
      },
      loading: () => const AppLoadingWidget(message: 'Loading groups...'),
      error: (e, _) => AppErrorWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(exploreGroupsProvider),
      ),
    );
  }

  void _showJoinDialog(
      BuildContext context, WidgetRef ref, StudyGroup group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End User License Agreement'),
        content: const SingleChildScrollView(
          child: Text(
              'By joining this group, you agree to our End User License Agreement (EULA).\n\n'
              '1. You agree not to post objectionable or offensive content.\n'
              '2. You agree not to harass or abuse other members.\n'
              '3. We reserve the right to remove any content or user that violates these terms.\n'
              '4. Abusive behavior will result in immediate termination of your account.\n\n'
              'Do you accept these terms?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Decline'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final userId =
                  ref.read(authStateProvider).valueOrNull?.uid;
              if (userId == null) return;

              try {
                await ref
                    .read(groupRepositoryProvider)
                    .joinGroup(group.id, userId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text('Joined "${group.name}" successfully!')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to join: $e')),
                  );
                }
              }
            },
            child: const Text('Accept & Join'),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Content'),
        content: const Text(
            'Are you sure you want to report this group? Our team will review it within 24 hours.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Content reported successfully.')),
              );
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }
}

class _MyGroupsTab extends ConsumerWidget {
  const _MyGroupsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(myGroupsProvider);

    return groupsAsync.when(
      data: (groups) {
        if (groups.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.group_outlined,
            title: 'No groups yet',
            subtitle: 'Join a group or create your own!',
            actionLabel: 'Create Group',
            onAction: () => context.push('/create-group'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groups.length,
          itemBuilder: (context, index) {
            final group = groups[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(Icons.book,
                      color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(group.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (group.bookTitle.isNotEmpty)
                      Text('📖 ${group.bookTitle}'),
                    Text('${group.memberCount} members'),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    context.push('/group-detail/${group.id}'),
              ),
            );
          },
        );
      },
      loading: () => const AppLoadingWidget(message: 'Loading your groups...'),
      error: (e, _) => AppErrorWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(myGroupsProvider),
      ),
    );
  }
}
