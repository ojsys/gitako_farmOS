import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/notifications_api.dart';

/// In-app notification inbox (M8). Lists the user's alerts and reminders; tap
/// to mark one read, or "Mark all read" in the app bar.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(notificationsProvider);

    Future<void> refresh() async {
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadCountProvider);
      await ref.read(notificationsProvider.future);
    }

    return Scaffold(
      backgroundColor: GitakoColors.background,
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('Notifications',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(notificationsApiProvider).markAllRead();
              await refresh();
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: feed.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _ErrorState(onRetry: refresh),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(GitakoSpacing.xl),
                child: Text('No notifications yet.',
                    style: TextStyle(color: GitakoColors.textSecondary)),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(GitakoSpacing.lg),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: GitakoSpacing.sm),
              itemBuilder: (_, i) => _NotificationTile(
                item: items[i],
                onTap: () async {
                  if (!items[i].isRead) {
                    await ref.read(notificationsApiProvider).markRead(items[i].id);
                    await refresh();
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final NotificationDto item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(GitakoSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        decoration: BoxDecoration(
          color: item.isRead ? GitakoColors.surface : GitakoColors.brandSoft,
          borderRadius: BorderRadius.circular(GitakoSpacing.md),
          border: Border.all(color: GitakoColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            if (item.body.isNotEmpty) ...[
              const SizedBox(height: GitakoSpacing.xs),
              Text(item.body,
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Couldn’t load notifications.',
              style: TextStyle(color: GitakoColors.textSecondary)),
          const SizedBox(height: GitakoSpacing.md),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
