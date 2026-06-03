import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/enterprise_metrics_repository.dart';
import 'edit_enterprise_sheet.dart';

/// Visual identity for an enterprise type (icon + accent + soft background).
({IconData icon, Color fg, Color bg}) enterpriseVisual(String type) {
  switch (type) {
    case 'crop_cycle':
      return (icon: Icons.grass, fg: GitakoColors.brandDeep, bg: GitakoColors.brandSoft);
    case 'pond':
      return (icon: Icons.set_meal, fg: const Color(0xFF5A4FB0), bg: const Color(0xFFECEAFB));
    case 'herd':
      return (icon: Icons.pets, fg: const Color(0xFF8E5A14), bg: const Color(0xFFFBEFD7));
    case 'processing_line':
      return (icon: Icons.factory_outlined, fg: const Color(0xFF5A6760), bg: GitakoColors.surfaceMuted);
    default: // flock
      return (icon: Icons.egg_outlined, fg: const Color(0xFF8E5A14), bg: const Color(0xFFFBEFD7));
  }
}

/// One-line "where it stands" summary from server-computed metrics.
String enterpriseSummary(EnterpriseMetrics m) {
  String n(num? v) => v == null ? '—' : NumberFormat('#,##0').format(v);
  switch (m.type) {
    case 'crop_cycle':
      final parts = <String>[
        if ((m.crop ?? '').isNotEmpty) m.crop!,
        if ((m.areaHa ?? 0) > 0) '${m.areaHa!.toStringAsFixed(m.areaHa! % 1 == 0 ? 0 : 1)} ha',
        if ((m.harvestKg ?? 0) > 0) '${n(m.harvestKg)} kg harvested',
      ];
      return parts.isEmpty ? 'Crop cycle' : parts.join(' · ');
    case 'herd':
      return [
        if ((m.species ?? '').isNotEmpty) m.species!,
        '${n(m.currentCount)}/${n(m.initialHerdSize)} head',
        if (m.mortalityPct != null) '${m.mortalityPct!.toStringAsFixed(1)}% mort.',
      ].join(' · ');
    case 'pond':
      return [
        if ((m.species ?? '').isNotEmpty) m.species!,
        '${n(m.currentCount)}/${n(m.initialFingerlingCount)} fish',
        if (m.survivalPct != null) '${m.survivalPct!.toStringAsFixed(0)}% survival',
      ].join(' · ');
    case 'processing_line':
      return [
        if ((m.process ?? '').isNotEmpty) m.process!.replaceAll('_', ' '),
        '${m.runsCount ?? 0} runs',
      ].join(' · ');
    default: // flock
      return [
        if ((m.breed ?? '').isNotEmpty)
          m.breed!.replaceAll('_', ' ')
        else if ((m.kind ?? '').isNotEmpty)
          m.kind!,
        '${n(m.currentCount)}/${n(m.initialBirdCount)} birds',
        if ((m.fcr ?? 0) > 0) 'FCR ${m.fcr!.toStringAsFixed(2)}',
      ].join(' · ');
  }
}

/// Reusable enterprise row used by My Enterprises + the Livestock hub.
/// Taps drill into the detail screen; metrics load lazily per card.
class EnterpriseCard extends ConsumerWidget {
  const EnterpriseCard({
    super.key,
    required this.enterprise,
    this.showActions = false,
    this.onDelete,
  });
  final Enterprise enterprise;
  final bool showActions;
  final Future<void> Function()? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vis = enterpriseVisual(enterprise.type);
    final metricsAsync = ref.watch(enterpriseMetricsProvider(enterprise.id));
    final m = metricsAsync.asData?.value;
    final subtitle = m != null
        ? enterpriseSummary(m)
        : enterprise.type.replaceAll('_', ' ');
    final state = m?.lifecycleState ?? enterprise.lifecycleState;

    return Material(
      color: GitakoColors.surface,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: () => context.push('/enterprises/${enterprise.id}'),
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Container(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: vis.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(vis.icon, color: vis.fg, size: 22),
              ),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(enterprise.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: GitakoSpacing.sm),
              _LifecycleChip(state: state),
              if (showActions)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: GitakoColors.textSecondary, size: 20),
                  onSelected: (v) {
                    if (v == 'edit') {
                      EditEnterpriseSheet.show(context, enterprise);
                    } else if (v == 'delete') {
                      onDelete?.call();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                )
              else
                const Icon(Icons.chevron_right, color: GitakoColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _LifecycleChip extends StatelessWidget {
  const _LifecycleChip({required this.state});
  final String state;
  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      'active' => ('Active', GitakoColors.success),
      'planned' => ('Planned', GitakoColors.warning),
      'completed' => ('Done', GitakoColors.brandDeep),
      _ => (state, GitakoColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}
