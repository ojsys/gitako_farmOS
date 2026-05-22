import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/sync/sync_engine.dart';
import '../sync/sync_status_indicator.dart';

/// Home shell modeled on /screens_download/mobile_home/Today's Farm Work.png.
/// Real activity listing comes with the Activity feature; this is the Weeks
/// 1–2 shell with working sync controls.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conflicts = ref.watch(syncConflictsProvider).asData?.value ?? const [];
    final hasConflicts = conflicts.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gitako',
          style: TextStyle(color: GitakoColors.brand, fontWeight: FontWeight.w700),
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: SyncStatusIndicator()),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Good morning',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: GitakoSpacing.xs),
            const Text(
              "Today's Farm Work",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: GitakoSpacing.lg),
            Container(
              padding: const EdgeInsets.all(GitakoSpacing.lg),
              decoration: BoxDecoration(
                color: GitakoColors.brandDeep,
                borderRadius: BorderRadius.circular(GitakoRadius.lg),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TODAY'S FARM WORK",
                    style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.2),
                  ),
                  SizedBox(height: GitakoSpacing.sm),
                  Text(
                    '0/0 done · ready to start',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
            if (hasConflicts) ...[
              const SizedBox(height: GitakoSpacing.md),
              _ConflictsBanner(count: conflicts.length),
            ],
            const Spacer(),
            Center(
              child: Text(
                'Real home implementation comes with the Activity feature.',
                textAlign: TextAlign.center,
                style: TextStyle(color: GitakoColors.textSecondary),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: GitakoColors.brandDeep,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Today'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Plan'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Records'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Money'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}

class _ConflictsBanner extends StatelessWidget {
  const _ConflictsBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFBE9E7),
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: () => context.push('/sync/conflicts'),
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          child: Row(
            children: [
              const Icon(Icons.merge_type, color: GitakoColors.danger),
              const SizedBox(width: GitakoSpacing.sm),
              Expanded(
                child: Text(
                  '$count sync conflict${count == 1 ? '' : 's'} need your decision',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.chevron_right, color: GitakoColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
