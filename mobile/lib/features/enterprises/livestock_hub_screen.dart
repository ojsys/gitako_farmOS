import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/remote/season_tasks_api.dart';
import '../../data/repositories/enterprise_metrics_repository.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../auth/active_tenant.dart';
import 'add_enterprise_sheet.dart';
import 'enterprise_card.dart';

const _livestockTypes = {'flock', 'herd', 'pond'};

/// Aggregated metrics for every livestock enterprise on a farm.
final _livestockMetricsProvider =
    FutureProvider.autoDispose.family<List<EnterpriseMetrics>, String>((ref, farmId) async {
  final ents = await ref.watch(enterprisesByFarmProvider(farmId).future);
  final live = ents.where((e) => _livestockTypes.contains(e.type)).toList();
  return Future.wait(
    live.map((e) => ref.watch(enterpriseMetricsProvider(e.id).future)),
  );
});

/// "Livestock" hub — animal-focused view across flocks, herds and ponds.
/// Modeled on /screens_download/livestock_hubandflock_detail/Livestock hub.png.
class LivestockHubScreen extends ConsumerWidget {
  const LivestockHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    if (farm == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final entsAsync = ref.watch(enterprisesByFarmProvider(farm.id));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('Livestock', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: GitakoColors.brandDeep),
            onPressed: () => AddEnterpriseSheet.show(context),
            tooltip: 'Add livestock',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: entsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (all) {
          final live = all.where((e) => _livestockTypes.contains(e.type)).toList();
          if (live.isEmpty) return _empty(context);
          return ListView(
            padding: const EdgeInsets.fromLTRB(
                GitakoSpacing.lg, 0, GitakoSpacing.lg, GitakoSpacing.xl),
            children: [
              const SizedBox(height: GitakoSpacing.sm),
              _Hero(farmId: farm.id, enterpriseCount: live.length),
              const SizedBox(height: GitakoSpacing.md),
              _QuickActions(),
              const SizedBox(height: GitakoSpacing.lg),
              _NeedsAttention(farmId: farm.id, livestock: live),
              const SizedBox(height: GitakoSpacing.lg),
              const Text('Enterprises',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const Text('Tap any to drill in',
                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              const SizedBox(height: GitakoSpacing.sm),
              for (final e in live) ...[
                EnterpriseCard(enterprise: e),
                const SizedBox(height: GitakoSpacing.sm),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.pets_outlined, size: 48, color: GitakoColors.textSecondary),
            const SizedBox(height: GitakoSpacing.md),
            const Text('No livestock yet — add a flock, herd or pond.',
                style: TextStyle(color: GitakoColors.textSecondary)),
            const SizedBox(height: GitakoSpacing.lg),
            ElevatedButton.icon(
              onPressed: () => AddEnterpriseSheet.show(context),
              icon: const Icon(Icons.add),
              label: const Text('Add livestock'),
            ),
          ],
        ),
      );
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.farmId, required this.enterpriseCount});
  final String farmId;
  final int enterpriseCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(_livestockMetricsProvider(farmId));
    final metrics = metricsAsync.asData?.value ?? const <EnterpriseMetrics>[];

    var animals = 0;
    var fcrSum = 0.0, fcrN = 0;
    var mortSum = 0.0, mortN = 0;
    var alerts = 0;
    for (final m in metrics) {
      animals += m.currentCount ?? 0;
      if ((m.fcr ?? 0) > 0) { fcrSum += m.fcr!; fcrN++; }
      if (m.mortalityPct != null) { mortSum += m.mortalityPct!; mortN++; }
      if (_isFlagged(m)) alerts++;
    }
    final avgFcr = fcrN == 0 ? null : fcrSum / fcrN;
    final avgMort = mortN == 0 ? null : mortSum / mortN;

    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFFBEFD7),
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ACROSS ALL ENTERPRISES',
              style: TextStyle(
                color: Color(0xFF8E5A14), fontSize: 11,
                letterSpacing: 0.6, fontWeight: FontWeight.w700,
              )),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Color(0xFF3A2B12)),
              children: [
                TextSpan(
                  text: metricsAsync.isLoading ? '…' : '$animals',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: '  animals', style: TextStyle(fontSize: 15)),
                TextSpan(
                  text: ' · $enterpriseCount enterprise${enterpriseCount == 1 ? '' : 's'}',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF8E5A14)),
                ),
              ],
            ),
          ),
          const SizedBox(height: GitakoSpacing.md),
          Row(
            children: [
              _stat('ANIMALS', '$animals'),
              _stat('AVG FCR', avgFcr == null ? '—' : avgFcr.toStringAsFixed(2)),
              _stat('AVG MORT.', avgMort == null ? '—' : '${avgMort.toStringAsFixed(1)}%'),
              _stat('ALERTS', '$alerts', warn: alerts > 0),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, {bool warn = false}) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(GitakoRadius.sm),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(
                    color: Color(0xFF8E5A14), fontSize: 9,
                    letterSpacing: 0.3, fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700,
                    color: warn ? GitakoColors.danger : const Color(0xFF3A2B12),
                  )),
            ],
          ),
        ),
      );
}

bool _isFlagged(EnterpriseMetrics m) {
  if (m.mortalityPct != null && m.mortalityPct! > (m.targetMortalityPct ?? 5)) return true;
  if ((m.fcr ?? 0) > 0 && m.targetFcr != null && m.fcr! > m.targetFcr! * 1.05) return true;
  if (m.survivalPct != null && m.survivalPct! < 70) return true;
  return false;
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _action(context, Icons.mic_none, 'Daily\nroutine', () => context.push('/plan')),
        _action(context, Icons.vaccines_outlined, 'Vaccin-\nations', null),
        _action(context, Icons.health_and_safety_outlined, 'Health\nlog', null),
        _action(context, Icons.inventory_2_outlined, 'Feed\nplan', () => context.push('/inventory')),
      ],
    );
  }

  Widget _action(BuildContext context, IconData icon, String label, VoidCallback? onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Material(
          color: GitakoColors.surface,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            onTap: onTap ??
                () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Coming soon')),
                    ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: GitakoSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GitakoRadius.md),
                border: Border.all(color: GitakoColors.border),
              ),
              child: Column(
                children: [
                  Icon(icon, color: GitakoColors.brandDeep, size: 22),
                  const SizedBox(height: 6),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.1)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NeedsAttention extends ConsumerWidget {
  const _NeedsAttention({required this.farmId, required this.livestock});
  final String farmId;
  final List<Enterprise> livestock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveIds = livestock.map((e) => e.id).toSet();
    final nameById = {for (final e in livestock) e.id: e.name};
    final tasksAsync = ref.watch(seasonTasksForFarmProvider);
    final tasks = (tasksAsync.asData?.value ?? const <SeasonTask>[])
        .where((t) => liveIds.contains(t.enterpriseId) && t.isOverdue && t.status != 'done')
        .toList()
      ..sort((a, b) => a.targetDate.compareTo(b.targetDate));

    if (tasks.isEmpty) return const SizedBox.shrink();
    final shown = tasks.take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Needs your attention',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        Text('${tasks.length} overdue · across all animals',
            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
        const SizedBox(height: GitakoSpacing.sm),
        for (final t in shown) ...[
          _AlertRow(
            title: t.label.isEmpty ? t.activityType : t.label,
            sub: '${nameById[t.enterpriseId] ?? "Livestock"} · overdue',
            onTap: () => context.push('/enterprises/${t.enterpriseId}'),
          ),
          const SizedBox(height: GitakoSpacing.sm),
        ],
      ],
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.title, required this.sub, required this.onTap});
  final String title;
  final String sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: GitakoColors.surface,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Container(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Row(
            children: [
              Container(width: 4, height: 36,
                  decoration: BoxDecoration(
                    color: GitakoColors.warning,
                    borderRadius: BorderRadius.circular(2),
                  )),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(sub,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                  ],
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
