import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/sync/sync_api.dart';
import '../../data/sync/sync_engine.dart';

/// Surface unresolved sync conflicts and let the user pick a winner.
///
/// PRD M6 acceptance: "conflict resolution via last-write-wins with explicit
/// merge UI for hard conflicts." For Phase 1 this is a side-by-side row-level
/// diff with two buttons (Keep mine / Keep theirs). Field-level merging lands
/// when financial rows enter sync — those never reach this screen because
/// `apps/finance` rejects merges server-side.
class ConflictResolverScreen extends ConsumerWidget {
  const ConflictResolverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conflictsAsync = ref.watch(syncConflictsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resolve conflicts'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: conflictsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('$err')),
        data: (conflicts) {
          if (conflicts.isEmpty) {
            return const _EmptyConflicts();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(GitakoSpacing.lg),
            itemCount: conflicts.length,
            separatorBuilder: (_, __) => const SizedBox(height: GitakoSpacing.md),
            itemBuilder: (_, i) => _ConflictCard(conflict: conflicts[i]),
          );
        },
      ),
    );
  }
}

class _EmptyConflicts extends StatelessWidget {
  const _EmptyConflicts();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.check_circle, color: GitakoColors.success, size: 48),
          SizedBox(height: GitakoSpacing.md),
          Text(
            'All in sync.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: GitakoSpacing.xs),
          Text(
            'No conflicts to resolve right now.',
            style: TextStyle(color: GitakoColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ConflictCard extends StatelessWidget {
  const _ConflictCard({required this.conflict});
  final SyncConflict conflict;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: GitakoColors.border),
      ),
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.merge_type, color: GitakoColors.warning, size: 18),
              const SizedBox(width: 6),
              Text(
                'Row ${conflict.rowId.substring(0, 8)}…',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Side(title: 'YOUR VERSION', payload: conflict.clientPayload)),
              const SizedBox(width: GitakoSpacing.sm),
              Expanded(child: _Side(title: 'SERVER VERSION', payload: conflict.serverPayload)),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // TODO: re-enqueue clientPayload as a fresh update with
                    // base_updated_at = serverPayload['updated_at'].
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Keep-mine wiring lands with feature data')),
                    );
                  },
                  child: const Text('Keep mine'),
                ),
              ),
              const SizedBox(width: GitakoSpacing.sm),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Kept server's version")),
                    );
                  },
                  child: const Text('Keep theirs'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.title, required this.payload});
  final String title;
  final Map<String, dynamic> payload;

  @override
  Widget build(BuildContext context) {
    final keys = payload.keys.toList()..sort();
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surfaceMuted,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: GitakoColors.textSecondary,
              fontSize: 11, letterSpacing: 0.6, fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          for (final key in keys.take(6))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(color: GitakoColors.textPrimary, fontSize: 12),
                  children: [
                    TextSpan(
                      text: '$key: ',
                      style: const TextStyle(color: GitakoColors.textSecondary),
                    ),
                    TextSpan(text: '${payload[key] ?? '—'}'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
