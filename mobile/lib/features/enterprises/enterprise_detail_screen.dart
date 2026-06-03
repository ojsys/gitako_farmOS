import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// hide TextDirection — intl also exports one, which shadows dart:ui's
// (used by TextPainter in the weight-curve painter).
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/theme.dart';
import '../../data/remote/season_tasks_api.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/enterprise_metrics_repository.dart';
import '../auth/active_tenant.dart';
import '../record/record_state.dart';

/// Single-enterprise view: header + metrics grid + margin card + activity feed.
/// Crops show yield/ha and harvest; flocks show FCR, mortality, days-on-feed.
class EnterpriseDetailScreen extends ConsumerWidget {
  const EnterpriseDetailScreen({super.key, required this.enterpriseId});
  final String enterpriseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    final metricsAsync = ref.watch(enterpriseMetricsProvider(enterpriseId));
    final m = metricsAsync.asData?.value;
    final title = (m?.name?.isNotEmpty ?? false) ? m!.name! : 'Enterprise';
    final showDayPill =
        m != null && m.type == 'flock' && m.cycleDay != null && m.cycleLength != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Text(title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
        actions: [
          if (showDayPill)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(child: _DayPill(day: m.cycleDay!, total: m.cycleLength!)),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: GitakoColors.textPrimary),
            onPressed: () => ref.invalidate(enterpriseMetricsProvider(enterpriseId)),
          ),
        ],
      ),
      body: metricsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (m) {
          if (farm == null) return const Center(child: Text('Loading…'));
          return _Body(metrics: m, farmId: farm.id);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.metrics, required this.farmId});
  final EnterpriseMetrics metrics;
  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFlock = metrics.type == 'flock';
    return ListView(
      padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, 100),
      children: [
        const SizedBox(height: GitakoSpacing.sm),
        if (isFlock) ...[
          _BroilerHero(m: metrics),
          const SizedBox(height: GitakoSpacing.md),
          _HeadingCard(m: metrics),
          const SizedBox(height: GitakoSpacing.md),
          _WeightCurveCard(m: metrics),
          const SizedBox(height: GitakoSpacing.lg),
          _TodayRoutine(enterpriseId: metrics.enterpriseId),
          const SizedBox(height: GitakoSpacing.lg),
        ] else ...[
          _Header(metrics: metrics),
          const SizedBox(height: GitakoSpacing.lg),
          if (metrics.type == 'crop_cycle')
            _CropMetrics(m: metrics)
          else if (metrics.type == 'herd')
            _HerdMetrics(m: metrics)
          else if (metrics.type == 'pond')
            _PondMetrics(m: metrics)
          else if (metrics.type == 'processing_line')
            _ProcessingMetrics(m: metrics)
          else
            _FlockMetrics(m: metrics),
          const SizedBox(height: GitakoSpacing.md),
          _MarginCard(m: metrics),
          const SizedBox(height: GitakoSpacing.lg),
        ],
        const Text('Recent activities',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: GitakoSpacing.sm),
        _RecentActivities(farmId: farmId, enterpriseId: metrics.enterpriseId),
      ],
    );
  }
}

/// Recent activity feed for one enterprise (shared by all enterprise types).
class _RecentActivities extends ConsumerWidget {
  const _RecentActivities({required this.farmId, required this.enterpriseId});
  final String farmId;
  final String enterpriseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allActivities = ref.watch(activityRepositoryProvider).watchByFarm(farmId);
    return StreamBuilder<List<ActivityWithEnterprise>>(
      stream: allActivities,
      builder: (context, snap) {
        final filtered = (snap.data ?? const [])
            .where((a) => a.enterprise.id == enterpriseId)
            .take(15)
            .toList();
        if (filtered.isEmpty) {
          return _EmptyState();
        }
        return Column(
          children: [
            for (final a in filtered)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _ActivityRow(item: a),
              ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.metrics});
  final EnterpriseMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final isCrop = metrics.type == 'crop_cycle';
    final isHerd = metrics.type == 'herd';
    final isPond = metrics.type == 'pond';
    final isProcessing = metrics.type == 'processing_line';
    final subtitle = switch (metrics.type) {
      'crop_cycle' =>
        '${metrics.crop ?? "Crop"}${metrics.variety != null && metrics.variety!.isNotEmpty ? " · ${metrics.variety}" : ""}',
      'herd' =>
        '${(metrics.species ?? "Livestock").toUpperCase()}${metrics.breed != null && metrics.breed!.isNotEmpty ? " · ${metrics.breed}" : ""}',
      'pond' =>
        '${(metrics.species ?? "Fish").toUpperCase()}${metrics.pondType != null && metrics.pondType!.isNotEmpty ? " · ${metrics.pondType}" : ""}',
      'processing_line' => (metrics.process ?? 'Processing').replaceAll('_', ' ').toUpperCase(),
      _ =>
        '${(metrics.kind ?? "Flock").toUpperCase()}${metrics.batchId != null && metrics.batchId!.isNotEmpty ? " · ${metrics.batchId}" : ""}',
    };
    final headerIcon = isCrop
        ? Icons.grass
        : isHerd
            ? Icons.pets
            : isPond
                ? Icons.set_meal
                : isProcessing
                    ? Icons.factory_outlined
                    : Icons.egg_outlined;
    final lifecycleColor = switch (metrics.lifecycleState) {
      'active' => const Color(0xFF1F8B4C),
      'planned' => const Color(0xFFB8761F),
      'completed' => GitakoColors.brandDeep,
      _ => GitakoColors.textSecondary,
    };
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: isCrop ? GitakoColors.brandSoft : const Color(0xFFFBEFD7),
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              headerIcon,
              color: isCrop ? GitakoColors.brandDeep : const Color(0xFF8E5A14),
              size: 24,
            ),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subtitle, style: const TextStyle(
                      color: GitakoColors.textSecondary,
                      fontSize: 11, letterSpacing: 0.4, fontWeight: FontWeight.w600,
                    )),
                Text(
                  switch (metrics.type) {
                    'crop_cycle' => (metrics.crop ?? 'Crop').toUpperCase(),
                    'herd' => (metrics.species ?? 'Livestock').toUpperCase(),
                    'pond' => (metrics.species ?? 'Fish').toUpperCase(),
                    'processing_line' =>
                      (metrics.process ?? 'Processing').replaceAll('_', ' ').toUpperCase(),
                    _ => (metrics.kind ?? 'Flock').toUpperCase(),
                  },
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(
                    metrics.lifecycleState.toUpperCase(),
                    style: TextStyle(
                      color: lifecycleColor, fontSize: 10, fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CropMetrics extends StatelessWidget {
  const _CropMetrics({required this.m});
  final EnterpriseMetrics m;
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        _MetricCell(label: 'AREA', value: '${(m.areaHa ?? 0).toStringAsFixed(1)} ha'),
        _MetricCell(
          label: 'YIELD / HA',
          value: m.yieldKgPerHa == null || m.yieldKgPerHa == 0
              ? '—'
              : '${NumberFormat('#,##0').format(m.yieldKgPerHa)} kg',
        ),
        _MetricCell(
          label: 'TOTAL HARVEST',
          value: m.harvestKg == null || m.harvestKg == 0
              ? '—'
              : '${NumberFormat('#,##0').format(m.harvestKg)} kg',
        ),
        _MetricCell(
          label: 'PLANTED',
          value: m.plantingDate ?? '—',
        ),
      ],
    );
  }
}

class _FlockMetrics extends StatelessWidget {
  const _FlockMetrics({required this.m});
  final EnterpriseMetrics m;
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        _MetricCell(
          label: 'BIRDS · ALIVE',
          value: '${m.currentCount ?? "—"} / ${m.initialBirdCount ?? "—"}',
        ),
        _MetricCell(
          label: 'MORTALITY',
          value: m.mortalityPct == null
              ? '—'
              : '${m.mortalityPct!.toStringAsFixed(1)}% (${m.mortalityCount ?? 0})',
          tone: (m.mortalityPct ?? 0) > 5 ? _MetricTone.warning : _MetricTone.neutral,
        ),
        _MetricCell(
          label: 'FCR',
          value: m.fcr == null || m.fcr == 0 ? '—' : m.fcr!.toStringAsFixed(2),
        ),
        _MetricCell(
          label: 'DAYS ON FEED',
          value: '${m.daysOnFeed ?? 0} d',
        ),
        _MetricCell(
          label: 'AVG WEIGHT',
          value: m.latestAvgWeightG == null || m.latestAvgWeightG == 0
              ? '—'
              : '${NumberFormat('#,##0').format(m.latestAvgWeightG)} g',
        ),
        _MetricCell(
          label: 'PROJECTED · D56',
          value: m.projectedMarketWeightG == null
              ? '—'
              : '${NumberFormat('#,##0').format(m.projectedMarketWeightG)} g',
        ),
      ],
    );
  }
}

class _HerdMetrics extends StatelessWidget {
  const _HerdMetrics({required this.m});
  final EnterpriseMetrics m;
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        _MetricCell(
          label: 'HEAD · ALIVE',
          value: '${m.currentCount ?? "—"} / ${m.initialHerdSize ?? "—"}',
        ),
        _MetricCell(
          label: 'MORTALITY',
          value: m.mortalityPct == null
              ? '—'
              : '${m.mortalityPct!.toStringAsFixed(1)}% (${m.mortalityCount ?? 0})',
          tone: (m.mortalityPct ?? 0) > 5 ? _MetricTone.warning : _MetricTone.neutral,
        ),
        _MetricCell(
          label: 'AVG DAILY GAIN',
          value: m.avgDailyGainKg == null
              ? '—'
              : '${m.avgDailyGainKg!.toStringAsFixed(2)} kg/d',
        ),
        _MetricCell(
          label: 'AVG WEIGHT',
          value: m.latestAvgWeightKg == null || m.latestAvgWeightKg == 0
              ? '—'
              : '${NumberFormat('#,##0.#').format(m.latestAvgWeightKg)} kg',
        ),
        _MetricCell(
          label: 'BREEDING',
          value: '${m.birthsCount ?? 0} born · ${m.matingsCount ?? 0} mated',
        ),
        _MetricCell(
          label: 'DAYS ON FARM',
          value: '${m.daysOnFarm ?? 0} d',
        ),
      ],
    );
  }
}

class _PondMetrics extends StatelessWidget {
  const _PondMetrics({required this.m});
  final EnterpriseMetrics m;
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        _MetricCell(
          label: 'FISH · ALIVE',
          value: '${m.currentCount ?? "—"} / ${m.initialFingerlingCount ?? "—"}',
        ),
        _MetricCell(
          label: 'SURVIVAL',
          value: m.survivalPct == null ? '—' : '${m.survivalPct!.toStringAsFixed(1)}%',
          tone: (m.survivalPct ?? 100) < 70 ? _MetricTone.warning : _MetricTone.neutral,
        ),
        _MetricCell(
          label: 'FCR',
          value: m.fcr == null || m.fcr == 0 ? '—' : m.fcr!.toStringAsFixed(2),
        ),
        _MetricCell(
          label: 'AVG WEIGHT',
          value: m.latestAvgWeightG == null || m.latestAvgWeightG == 0
              ? '—'
              : '${NumberFormat('#,##0').format(m.latestAvgWeightG)} g',
        ),
        _MetricCell(
          label: 'DAYS IN CULTURE',
          value: '${m.daysInCulture ?? 0} d',
        ),
        _MetricCell(
          label: 'HARVESTED',
          value: m.harvestKg == null || m.harvestKg == 0
              ? '—'
              : '${NumberFormat('#,##0').format(m.harvestKg)} kg',
        ),
      ],
    );
  }
}

class _ProcessingMetrics extends StatelessWidget {
  const _ProcessingMetrics({required this.m});
  final EnterpriseMetrics m;
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        _MetricCell(
          label: 'YIELD RATIO',
          value: m.yieldRatio == null || m.yieldRatio == 0
              ? '—'
              : '${(m.yieldRatio! * 100).toStringAsFixed(0)}%',
        ),
        _MetricCell(label: 'RUNS', value: '${m.runsCount ?? 0}'),
        _MetricCell(
          label: 'OUTPUT',
          value: m.totalOutputKg == null || m.totalOutputKg == 0
              ? '—'
              : '${NumberFormat('#,##0').format(m.totalOutputKg)} kg',
        ),
        _MetricCell(
          label: 'INPUT',
          value: m.totalInputKg == null || m.totalInputKg == 0
              ? '—'
              : '${NumberFormat('#,##0').format(m.totalInputKg)} kg',
        ),
      ],
    );
  }
}

enum _MetricTone { neutral, warning }

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label, required this.value, this.tone = _MetricTone.neutral,
  });
  final String label;
  final String value;
  final _MetricTone tone;

  @override
  Widget build(BuildContext context) {
    final isWarn = tone == _MetricTone.warning;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: isWarn ? const Color(0xFFFBEFD7) : GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: isWarn ? const Color(0xFFE5C68A) : GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(
                color: GitakoColors.textSecondary,
                fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: isWarn ? const Color(0xFFB8761F) : GitakoColors.textPrimary,
              )),
        ],
      ),
    );
  }
}

class _MarginCard extends StatelessWidget {
  const _MarginCard({required this.m});
  final EnterpriseMetrics m;

  @override
  Widget build(BuildContext context) {
    final net = m.grossMarginKobo;
    final netColor = net >= 0 ? const Color(0xFF1F8B4C) : const Color(0xFFB23A2B);
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Gross margin',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: m.marginStatus == 'actual'
                      ? GitakoColors.brandSoft
                      : const Color(0xFFFBEFD7),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Text(
                  m.marginStatus == 'actual' ? 'Actual' : 'Projected',
                  style: TextStyle(
                    color: m.marginStatus == 'actual'
                        ? GitakoColors.brandDeep
                        : const Color(0xFF8E5A14),
                    fontSize: 10, fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.sm),
          Text(
            '${net >= 0 ? '+' : '−'}₦${NumberFormat('#,##0').format(net.abs() / 100)}',
            style: TextStyle(
              fontSize: 28, fontWeight: FontWeight.w700,
              color: netColor, letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'In ₦${NumberFormat('#,##0').format(m.grossRevenueKobo / 100)}'
            ' · Out ₦${NumberFormat('#,##0').format(m.totalCostKobo / 100)}',
            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});
  final ActivityWithEnterprise item;
  @override
  Widget build(BuildContext context) {
    final at = DateTime.tryParse(item.activity.occurredAt)?.toLocal();
    final label = at == null ? '' : DateFormat('MMM d · HH:mm').format(at);
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              color: item.activity.approvedAt != null
                  ? GitakoColors.brandDeep
                  : const Color(0xFFB8761F),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_humanize(item.activity.type),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                if (item.activity.notes.isNotEmpty)
                  Text(item.activity.notes,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(label,
              style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }

  static String _humanize(String type) {
    return type
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: const Center(
        child: Text('No activities recorded yet for this enterprise.',
            style: TextStyle(color: GitakoColors.textSecondary)),
      ),
    );
  }
}

// ───────────────────────── Broiler / poultry detail ─────────────────────────

const _cream = Color(0xFFFBEFD7);
const _creamBorder = Color(0xFFE5C68A);
const _amberInk = Color(0xFF8E5A14);
const _profitOrange = Color(0xFFD9772B);

class _DayPill extends StatelessWidget {
  const _DayPill({required this.day, required this.total});
  final int day;
  final int total;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: _creamBorder),
      ),
      child: Text('Day $day / $total',
          style: const TextStyle(
            color: _amberInk, fontSize: 12, fontWeight: FontWeight.w700,
          )),
    );
  }
}

/// Cream hero: breed + stock date, batch title, headline KPIs with targets.
class _BroilerHero extends StatelessWidget {
  const _BroilerHero({required this.m});
  final EnterpriseMetrics m;

  @override
  Widget build(BuildContext context) {
    final breedLabel = m.breed == null || m.breed!.isEmpty
        ? (m.kind ?? 'Broilers')
        : m.breed!.replaceAll('_', ' ').toUpperCase();
    final stocked = _fmtDate(m.placedDate);
    final weeks = m.cycleLength == null ? null : (m.cycleLength! / 7).round();
    final title = weeks == null
        ? '${m.kind ?? "Broilers"} batch'
        : '${m.kind ?? "Broilers"} · $weeks-week batch';

    final avgKg = m.latestAvgWeightG == null
        ? null
        : m.latestAvgWeightG! / 1000;
    final targetKg = m.targetMarketWeightG == null
        ? null
        : m.targetMarketWeightG! / 1000;

    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$breedLabel${stocked.isEmpty ? "" : " · STOCKED $stocked"}',
                      style: const TextStyle(
                        color: _amberInk, fontSize: 11,
                        letterSpacing: 0.4, fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(title,
                        style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700,
                          color: Color(0xFF3A2B12), height: 1.1,
                        )),
                  ],
                ),
              ),
              const SizedBox(width: GitakoSpacing.sm),
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0A43B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.egg_outlined, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          Row(
            children: [
              _HeroStat(
                label: 'ALIVE',
                value: '${m.currentCount ?? "—"}',
                sub: m.initialBirdCount == null ? null : 'of ${m.initialBirdCount}',
              ),
              _HeroStat(
                label: 'MORTAL.',
                value: m.mortalityPct == null
                    ? '—'
                    : '${m.mortalityPct!.toStringAsFixed(1)}%',
                sub: m.targetMortalityPct == null
                    ? null
                    : 'target ${m.targetMortalityPct!.toStringAsFixed(0)}%',
                warn: (m.mortalityPct ?? 0) > (m.targetMortalityPct ?? 99),
              ),
              _HeroStat(
                label: 'FCR',
                value: m.fcr == null ? '—' : m.fcr!.toStringAsFixed(2),
                sub: m.targetFcr == null
                    ? null
                    : 'target ${m.targetFcr!.toStringAsFixed(2)}',
                warn: (m.fcr ?? 0) > (m.targetFcr ?? 99) && m.fcr != null,
              ),
              _HeroStat(
                label: 'AVG WT',
                value: avgKg == null ? '—' : '${avgKg.toStringAsFixed(2)} kg',
                sub: targetKg == null
                    ? null
                    : 'target ${targetKg.toStringAsFixed(1)}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label, required this.value, this.sub, this.warn = false,
  });
  final String label;
  final String value;
  final String? sub;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(
                color: _amberInk, fontSize: 10,
                letterSpacing: 0.4, fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: warn ? GitakoColors.danger : const Color(0xFF3A2B12),
              )),
          if (sub != null)
            Text(sub!, style: const TextStyle(
                  color: _amberInk, fontSize: 10,
                )),
        ],
      ),
    );
  }
}

/// "Where this batch is heading" — projected revenue / profit + insight.
class _HeadingCard extends StatelessWidget {
  const _HeadingCard({required this.m});
  final EnterpriseMetrics m;

  @override
  Widget build(BuildContext context) {
    final hasProjection = m.projectedRevenueKobo != null;
    final losing = (m.planDeltaKobo ?? 0) < 0;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Where this batch is heading',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 2),
          const Text('Based on current performance',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
          const SizedBox(height: GitakoSpacing.md),
          if (hasProjection)
            Row(
              children: [
                _Projection(
                  label: 'PROJECTED REVENUE',
                  kobo: m.projectedRevenueKobo!,
                  color: GitakoColors.warning,
                ),
                _Projection(
                  label: 'PROJECTED PROFIT',
                  kobo: m.projectedProfitKobo ?? 0,
                  color: _profitOrange,
                ),
              ],
            ),
          if (hasProjection && m.insight != null)
            const SizedBox(height: GitakoSpacing.md),
          if (m.insight != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  losing ? Icons.warning_amber_rounded : Icons.info_outline,
                  size: 16,
                  color: losing ? GitakoColors.warning : GitakoColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(m.insight!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: losing ? _amberInk : GitakoColors.textSecondary,
                      )),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Projection extends StatelessWidget {
  const _Projection({required this.label, required this.kobo, required this.color});
  final String label;
  final int kobo;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final neg = kobo < 0;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(
                color: GitakoColors.textSecondary, fontSize: 10,
                letterSpacing: 0.4, fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 4),
          Text(
            '${neg ? "−" : ""}₦${NumberFormat('#,##0').format(kobo.abs() / 100)}',
            style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w700, color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Actual-vs-target weight curve with a "Weigh today" shortcut.
class _WeightCurveCard extends ConsumerWidget {
  const _WeightCurveCard({required this.m});
  final EnterpriseMetrics m;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = m.weightSeries;
    final latestKg = m.latestAvgWeightG == null ? null : m.latestAvgWeightG! / 1000;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Weight curve',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    SizedBox(height: 2),
                    Text('Actual vs target · weekly samples',
                        style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _weighToday(context, ref),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: GitakoColors.brandSoft,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 14, color: GitakoColors.brandDeep),
                      SizedBox(width: 4),
                      Text('Weigh today',
                          style: TextStyle(
                            color: GitakoColors.brandDeep,
                            fontSize: 12, fontWeight: FontWeight.w700,
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          if (series.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text('No weight data yet — tap “Weigh today”.',
                    style: TextStyle(color: GitakoColors.textSecondary)),
              ),
            )
          else
            SizedBox(
              height: 170,
              child: CustomPaint(
                size: Size.infinite,
                painter: _WeightCurvePainter(series: series, latestKg: latestKg),
              ),
            ),
          const SizedBox(height: GitakoSpacing.sm),
          Row(
            children: [
              _LegendDot(color: GitakoColors.brandDeep, label: 'Actual', dashed: false),
              const SizedBox(width: GitakoSpacing.md),
              _LegendDot(color: GitakoColors.textSecondary, label: 'Target', dashed: true),
            ],
          ),
        ],
      ),
    );
  }

  void _weighToday(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(recordControllerProvider.notifier);
    notifier.reset();
    notifier.setEnterprise(id: m.enterpriseId, name: m.name ?? 'Batch', kind: 'flock');
    notifier.setActivityType(ActivityType.weigh);
    context.push('/record/speak');
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label, required this.dashed});
  final Color color;
  final String label;
  final bool dashed;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 14, height: 3,
          decoration: BoxDecoration(
            color: dashed ? null : color,
            border: dashed ? Border.all(color: color) : null,
            borderRadius: BorderRadius.circular(2),
          )),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(
              color: GitakoColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _WeightCurvePainter extends CustomPainter {
  _WeightCurvePainter({required this.series, required this.latestKg});
  final List<WeightPoint> series;
  final double? latestKg;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 28.0;
    const bottomPad = 20.0;
    const topPad = 14.0;
    final chartW = size.width - leftPad;
    final chartH = size.height - bottomPad - topPad;

    final days = series.map((p) => p.day).toList();
    final minDay = days.first.toDouble();
    final maxDay = days.last.toDouble();
    final daySpan = (maxDay - minDay) == 0 ? 1 : (maxDay - minDay);

    var maxG = 0;
    for (final p in series) {
      if ((p.targetG ?? 0) > maxG) maxG = p.targetG ?? 0;
      if ((p.actualG ?? 0) > maxG) maxG = p.actualG ?? 0;
    }
    final maxKg = (maxG / 1000).ceilToDouble().clamp(1, 100);

    double dx(int day) => leftPad + (day - minDay) / daySpan * chartW;
    double dy(num grams) => topPad + chartH - (grams / 1000) / maxKg * chartH;

    final grid = Paint()
      ..color = GitakoColors.border
      ..strokeWidth = 1;
    final axisText = TextPainter(textDirection: TextDirection.ltr);
    for (var k = 0; k <= maxKg; k++) {
      final y = topPad + chartH - k / maxKg * chartH;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width, y), grid);
      axisText
        ..text = TextSpan(
            text: k.toStringAsFixed(k == maxKg ? 1 : 0),
            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 9))
        ..layout();
      axisText.paint(canvas, Offset(0, y - 6));
    }

    // X labels (a few, to avoid crowding).
    for (var idx = 0; idx < series.length; idx++) {
      final showEvery = (series.length / 7).ceil().clamp(1, 99);
      if (idx % showEvery != 0 && idx != series.length - 1) continue;
      final d = series[idx].day;
      axisText
        ..text = TextSpan(
            text: 'D$d',
            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 9))
        ..layout();
      axisText.paint(canvas, Offset(dx(d) - 8, size.height - 14));
    }

    // Target dashed line.
    final targetPaint = Paint()
      ..color = GitakoColors.textSecondary
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    Path? targetPath;
    for (final p in series) {
      if (p.targetG == null) continue;
      final o = Offset(dx(p.day), dy(p.targetG!));
      if (targetPath == null) {
        targetPath = Path()..moveTo(o.dx, o.dy);
      } else {
        targetPath.lineTo(o.dx, o.dy);
      }
    }
    if (targetPath != null) {
      canvas.drawPath(_dash(targetPath), targetPaint);
    }

    // Actual solid line + dots.
    final actualPaint = Paint()
      ..color = GitakoColors.brandDeep
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()..color = GitakoColors.brandDeep;
    Path? actualPath;
    Offset? lastActual;
    for (final p in series) {
      if (p.actualG == null) continue;
      final o = Offset(dx(p.day), dy(p.actualG!));
      if (actualPath == null) {
        actualPath = Path()..moveTo(o.dx, o.dy);
      } else {
        actualPath.lineTo(o.dx, o.dy);
      }
      canvas.drawCircle(o, 3, dotPaint);
      lastActual = o;
    }
    if (actualPath != null) canvas.drawPath(actualPath, actualPaint);

    // Latest tooltip badge.
    if (lastActual != null && latestKg != null) {
      final label = '${latestKg!.toStringAsFixed(2)} kg';
      final tp = TextPainter(
        text: TextSpan(
            text: label,
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      final bw = tp.width + 14;
      const bh = 22.0;
      var bx = lastActual.dx - bw / 2;
      bx = bx.clamp(leftPad, size.width - bw);
      final by = (lastActual.dy - bh - 8).clamp(0.0, size.height - bh);
      final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, bw, bh), const Radius.circular(6));
      canvas.drawRRect(rect, Paint()..color = const Color(0xFF1A1A17));
      tp.paint(canvas, Offset(bx + 7, by + 4));
    }
  }

  Path _dash(Path source, {double on = 5, double off = 4}) {
    final dest = Path();
    for (final metric in source.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final len = (dist + on).clamp(0.0, metric.length);
        dest.addPath(metric.extractPath(dist, len), Offset.zero);
        dist += on + off;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(_WeightCurvePainter old) =>
      old.series != series || old.latestKg != latestKg;
}

/// Today's GAP routine tasks for this enterprise, with quick-complete.
class _TodayRoutine extends ConsumerWidget {
  const _TodayRoutine({required this.enterpriseId});
  final String enterpriseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(seasonTasksForEnterpriseProvider(enterpriseId));
    return tasksAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (all) {
        final now = DateTime.now();
        bool isToday(DateTime d) =>
            d.year == now.year && d.month == now.month && d.day == now.day;
        final today = all.where((t) => isToday(t.targetDate)).toList()
          ..sort((a, b) => a.targetDate.compareTo(b.targetDate));
        final doneCount = today.where((t) => t.status == 'done').length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Today’s routine',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
                GestureDetector(
                  onTap: () => context.push('/plan?enterprise=$enterpriseId'),
                  child: const Text('Open →',
                      style: TextStyle(
                        color: GitakoColors.brandDeep,
                        fontWeight: FontWeight.w700, fontSize: 13,
                      )),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              today.isEmpty
                  ? 'No tasks scheduled today'
                  : '$doneCount of ${today.length} tasks',
              style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: GitakoSpacing.sm),
            if (today.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: GitakoColors.surface,
                  borderRadius: BorderRadius.circular(GitakoRadius.md),
                  border: Border.all(color: GitakoColors.border),
                ),
                child: Column(
                  children: [
                    for (var idx = 0; idx < today.length; idx++) ...[
                      if (idx > 0) const Divider(height: 1),
                      _RoutineRow(
                        task: today[idx],
                        onComplete: () => _complete(context, ref, today[idx]),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _complete(BuildContext context, WidgetRef ref, SeasonTask t) async {
    if (t.status == 'done') return;
    final tenant = ref.read(activeFarmProvider).asData?.value?.id;
    if (tenant == null) return;
    try {
      await ref.read(seasonTasksApiProvider).complete(t.id, tenant);
      ref.invalidate(seasonTasksForEnterpriseProvider(enterpriseId));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t mark done — try again')),
        );
      }
    }
  }
}

class _RoutineRow extends StatelessWidget {
  const _RoutineRow({required this.task, required this.onComplete});
  final SeasonTask task;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final done = task.status == 'done';
    return InkWell(
      onTap: done ? null : onComplete,
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.md),
        child: Row(
          children: [
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? GitakoColors.success : Colors.transparent,
                border: Border.all(
                  color: done ? GitakoColors.success : GitakoColors.border,
                  width: 2,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: GitakoSpacing.md),
            Expanded(
              child: Text(
                task.label.isEmpty ? task.activityType : task.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 14,
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done ? GitakoColors.textSecondary : GitakoColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _fmtDate(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return DateFormat('MMM d').format(d).toUpperCase();
}
