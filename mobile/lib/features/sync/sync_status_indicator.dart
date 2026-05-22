import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/sync/sync_engine.dart';

/// Compact sync status chip — green when idle, amber spinner when syncing,
/// grey when offline, red on error. Tapping triggers a manual sync.
///
/// Matches the "All saved" pill in the top-right of
/// /screens_download/mobile_home/Today's Farm Work.png.
class SyncStatusIndicator extends ConsumerWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider).asData?.value ?? SyncStatus.idle;
    final pending = ref.watch(syncPendingCountProvider).asData?.value ?? 0;

    final (color, bg, label, icon) = switch (status) {
      SyncStatus.idle => pending == 0
          ? (GitakoColors.success, GitakoColors.brandSoft, 'All saved', Icons.check_circle)
          : (GitakoColors.warning, GitakoColors.brandSoft, '$pending pending', Icons.cloud_upload_outlined),
      SyncStatus.syncing => (GitakoColors.brandDeep, GitakoColors.brandSoft, 'Syncing…', Icons.sync),
      SyncStatus.offline => (GitakoColors.textSecondary, GitakoColors.surfaceMuted, 'Offline · $pending pending', Icons.cloud_off_outlined),
      SyncStatus.error => (GitakoColors.danger, const Color(0xFFFBE9E7), 'Sync error', Icons.error_outline),
    };

    return InkWell(
      onTap: () => ref.read(syncEngineProvider).requestSync(),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (status == SyncStatus.syncing)
              const SizedBox(
                width: 12, height: 12,
                child: CircularProgressIndicator(strokeWidth: 1.6, color: GitakoColors.brandDeep),
              )
            else
              Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
