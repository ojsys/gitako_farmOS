import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';

class SyncStatusScreen extends StatelessWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Sync', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(GitakoSpacing.lg),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(GitakoRadius.lg),
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: const BoxDecoration(color: GitakoColors.success, shape: BoxShape.circle),
                  child: const Icon(Icons.check, color: Colors.white, size: 28),
                ),
                const SizedBox(width: GitakoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('ALL SAVED', style: TextStyle(color: GitakoColors.textSecondary, fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w600)),
                      Text('Everything is up to date', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Last sync just now — 312 records, 18 photos, 4 budgets, 2 enterprises.',
            style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: GitakoSpacing.xl),
          const Text('Just synced', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          const Text('Last hour', style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
          const SizedBox(height: GitakoSpacing.md),
          _SyncItem(icon: Icons.mic, label: 'Feed · 120kg grower', time: '06:32'),
          _SyncItem(icon: Icons.warning_amber_rounded, label: 'Mortality · 2 birds', time: '06:15', sub: '1 photo'),
          _SyncItem(icon: Icons.gesture, label: 'Top-dress · Block A', time: '08:12', sub: '1 photo'),
          _SyncItem(icon: Icons.receipt_long, label: 'Vet visit · ₦8,000', time: 'Yesterday'),
          _SyncItem(icon: Icons.people_outline, label: 'Casual labour · 4 ppl', time: 'Yesterday'),
          const SizedBox(height: GitakoSpacing.xl),
          const Text('How sync works', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: GitakoSpacing.md),
          _SyncRule(icon: Icons.wifi, title: 'Auto-sync on Wi-Fi', detail: 'Big uploads (photos, videos) wait for Wi-Fi'),
          _SyncRule(icon: Icons.sync, title: 'Critical records first', detail: 'Vaccines, mortality, harvests sync ahead of routine logs'),
          _SyncRule(icon: Icons.warning_amber_outlined, title: 'Conflicts', detail: 'If two people edit the same record, we ask who\'s right'),
        ],
      ),
    );
  }
}

class _SyncItem extends StatelessWidget {
  const _SyncItem({required this.icon, required this.label, required this.time, this.sub});
  final IconData icon;
  final String label;
  final String time;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(GitakoSpacing.md),
        decoration: BoxDecoration(
          color: GitakoColors.surface,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          border: Border.all(color: GitakoColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: GitakoColors.textSecondary, size: 20),
            const SizedBox(width: GitakoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(time, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            if (sub != null) ...[
              Text(sub!, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              const SizedBox(width: 8),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: GitakoColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: const [
                  Icon(Icons.check, color: GitakoColors.success, size: 10),
                  SizedBox(width: 4),
                  Text('Saved', style: TextStyle(color: GitakoColors.success, fontWeight: FontWeight.w600, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SyncRule extends StatelessWidget {
  const _SyncRule({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: GitakoSpacing.md),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: GitakoColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: GitakoColors.success, size: 20),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text(detail, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
