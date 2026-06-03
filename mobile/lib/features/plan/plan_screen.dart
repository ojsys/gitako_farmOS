import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart' as db;
import '../../data/remote/season_tasks_api.dart';
import '../../data/repositories/enterprise_plan_repository.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/repositories/farm_repository.dart';
import '../auth/active_tenant.dart';
import 'budget_line_editor.dart';

/// "Plan a season" — per-enterprise budget + calendar + expected outcome.
/// Matches /screens_download/mobile_plan/Plan _ budget.png and the prototype
/// at src/mobile-plan.jsx.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, this.initialEnterpriseId});

  /// Open the plan focused on a specific enterprise (e.g. from a livestock
  /// batch's "Today's routine"). Falls back to the first enterprise if null.
  final String? initialEnterpriseId;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

enum _Tab { budget, calendar, expected }

class _PlanScreenState extends ConsumerState<PlanScreen> {
  _Tab _tab = _Tab.budget;
  String? _enterpriseId;

  @override
  void initState() {
    super.initState();
    _enterpriseId = widget.initialEnterpriseId;
  }

  @override
  Widget build(BuildContext context) {
    final farmAsync = ref.watch(activeFarmProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Plan a season',
            style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Plan a new season',
            onPressed: () => context.push('/plan/new'),
          ),
        ],
      ),
      body: farmAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (farm) {
          if (farm == null) return const _Empty(message: 'Set up a farm first.');
          return _PlanBody(
            farmId: farm.id,
            enterpriseId: _enterpriseId,
            onPickEnterprise: (id) => setState(() => _enterpriseId = id),
            tab: _tab,
            onTab: (t) => setState(() => _tab = t),
          );
        },
      ),
    );
  }
}

class _PlanBody extends ConsumerWidget {
  const _PlanBody({
    required this.farmId,
    required this.enterpriseId,
    required this.onPickEnterprise,
    required this.tab,
    required this.onTab,
  });

  final String farmId;
  final String? enterpriseId;
  final void Function(String?) onPickEnterprise;
  final _Tab tab;
  final void Function(_Tab) onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entAsync = ref.watch(enterprisesByFarmProvider(farmId));
    return entAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (enterprises) {
        if (enterprises.isEmpty) {
          return _Empty(
            message: 'No seasons yet. Plan a new season to generate its calendar '
                'and GAP activities automatically.',
            actionLabel: 'Plan a new season',
            onAction: () => context.push('/plan/new'),
          );
        }
        final current = enterpriseId != null
            ? enterprises.firstWhere(
                (e) => e.id == enterpriseId,
                orElse: () => enterprises.first,
              )
            : enterprises.first;
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(enterprisePlanProvider(current.id));
            ref.invalidate(seasonTasksForEnterpriseProvider(current.id));
          },
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              if (enterprises.length > 1)
                _EnterpriseSwitcher(
                  enterprises: enterprises,
                  selectedId: current.id,
                  onPick: onPickEnterprise,
                ),
              _Hero(enterprise: current),
              const SizedBox(height: GitakoSpacing.md),
              _Tabs(current: tab, onTap: onTab),
              const SizedBox(height: GitakoSpacing.sm),
              if (tab == _Tab.budget) _BudgetTab(enterprise: current),
              if (tab == _Tab.calendar) _CalendarTab(enterprise: current),
              if (tab == _Tab.expected) _ExpectedTab(enterprise: current),
              const SizedBox(height: GitakoSpacing.lg),
              _LockCta(enterprise: current),
            ],
          ),
        );
      },
    );
  }
}

// ---------- Enterprise switcher (above the hero) ----------

class _EnterpriseSwitcher extends StatelessWidget {
  const _EnterpriseSwitcher({
    required this.enterprises,
    required this.selectedId,
    required this.onPick,
  });
  final List<db.Enterprise> enterprises;
  final String selectedId;
  final void Function(String) onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GitakoSpacing.lg, GitakoSpacing.sm, GitakoSpacing.lg, 0),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: enterprises.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final e = enterprises[i];
            final selected = e.id == selectedId;
            return ChoiceChip(
              label: Text(e.name, overflow: TextOverflow.ellipsis),
              selected: selected,
              onSelected: (_) => onPick(e.id),
            );
          },
        ),
      ),
    );
  }
}

// ---------- Hero money card ----------

/// Per-enterprise-type styling for the plan hero, so a livestock season flows
/// with the cream/amber design language rather than the crop-green default.
({Color tint, Color pillBg, Color pillFg, String label}) _planPalette(String type) {
  switch (type) {
    case 'crop_cycle':
      return (tint: GitakoColors.brandSoft, pillBg: GitakoColors.brandSoft,
          pillFg: GitakoColors.brandDeep, label: 'Crop');
    case 'pond':
      return (tint: const Color(0xFFECEAFB), pillBg: const Color(0xFFECEAFB),
          pillFg: const Color(0xFF5A4FB0), label: 'Fish');
    case 'herd':
      return (tint: const Color(0xFFFBEFD7), pillBg: const Color(0xFFFBEFD7),
          pillFg: const Color(0xFF8E5A14), label: 'Livestock');
    case 'processing_line':
      return (tint: GitakoColors.surfaceMuted, pillBg: GitakoColors.surfaceMuted,
          pillFg: GitakoColors.textSecondary, label: 'Processing');
    default: // flock
      return (tint: const Color(0xFFFBEFD7), pillBg: const Color(0xFFFBEFD7),
          pillFg: const Color(0xFF8E5A14), label: 'Poultry');
  }
}

/// "per hectare / per 100 birds / head / fish" note for the cost breakdown —
/// makes the scaling basis of the auto-generated estimate explicit.
String? _budgetUnitNote(db.Enterprise e, int totalKobo) {
  if (totalKobo <= 0) return null;
  final attrs = _decodeAttrs(e.attrsJson);
  num? n(Object? v) => v is num ? v : (v is String ? num.tryParse(v) : null);
  num? per100(Object? v) {
    final x = n(v);
    return (x == null || x <= 0) ? null : x / 100;
  }
  switch (e.type) {
    case 'crop_cycle':
      final a = n(attrs['area_ha']);
      if (a == null || a <= 0) return null;
      return 'per hectare ${_fmtNaira((totalKobo / a).round())}';
    case 'flock':
      final s = per100(attrs['bird_count']);
      return s == null ? null : 'per 100 birds ${_fmtNaira((totalKobo / s).round())}';
    case 'herd':
      final s = per100(attrs['herd_size']);
      return s == null ? null : 'per 100 head ${_fmtNaira((totalKobo / s).round())}';
    case 'pond':
      final s = per100(attrs['fingerling_count']);
      return s == null ? null : 'per 100 fish ${_fmtNaira((totalKobo / s).round())}';
    default:
      return null;
  }
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.enterprise});
  final db.Enterprise enterprise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(enterprisePlanProvider(enterprise.id));
    final isCrop = enterprise.type == 'crop_cycle';
    final palette = _planPalette(enterprise.type);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GitakoSpacing.lg, GitakoSpacing.md, GitakoSpacing.lg, 0),
      child: Container(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [GitakoColors.surface, palette.tint],
          ),
          borderRadius: BorderRadius.circular(GitakoRadius.lg),
          border: Border.all(color: GitakoColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _heroSubtitle(enterprise, isCrop),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: GitakoColors.textSecondary,
                    ),
                  ),
                ),
                _Pill(
                  label: palette.label,
                  bg: palette.pillBg,
                  fg: palette.pillFg,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              enterprise.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 1.15,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
            planAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: LinearProgressIndicator(minHeight: 2),
              ),
              error: (e, _) => Text('Couldn’t load plan: $e',
                  style: const TextStyle(color: GitakoColors.danger, fontSize: 12)),
              data: (plan) => _HeroMoney(plan: plan),
            ),
          ],
        ),
      ),
    );
  }

  String _heroSubtitle(db.Enterprise e, bool isCrop) {
    final attrs = _decodeAttrs(e.attrsJson);
    String pretty(Object? v) =>
        v is String ? v.replaceAll('_', ' ') : '';
    switch (e.type) {
      case 'crop_cycle':
        return [
          if (attrs['area_ha'] != null) '${_fmtNumber(attrs['area_ha'])} ha',
          if (pretty(attrs['variety']).isNotEmpty) pretty(attrs['variety']),
        ].join(' · ').toUpperCase();
      case 'herd':
        return [
          if (attrs['herd_size'] != null) '${attrs['herd_size']} head',
          if (pretty(attrs['species']).isNotEmpty) pretty(attrs['species']),
          if (pretty(attrs['breed']).isNotEmpty) pretty(attrs['breed']),
        ].join(' · ').toUpperCase();
      case 'pond':
        return [
          if (attrs['fingerling_count'] != null) '${attrs['fingerling_count']} fish',
          if (pretty(attrs['species']).isNotEmpty) pretty(attrs['species']),
        ].join(' · ').toUpperCase();
      case 'processing_line':
        return pretty(attrs['process']).toUpperCase();
      default: // flock
        return [
          if (attrs['bird_count'] != null) '${attrs['bird_count']} birds',
          if (pretty(attrs['breed']).isNotEmpty)
            pretty(attrs['breed'])
          else if (pretty(attrs['kind']).isNotEmpty)
            pretty(attrs['kind']),
        ].join(' · ').toUpperCase();
    }
  }
}

class _HeroMoney extends StatelessWidget {
  const _HeroMoney({required this.plan});
  final EnterprisePlan plan;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _MoneyStat(label: 'Money to spend', kobo: plan.totalBudgetKobo)),
            Expanded(child: _MoneyStat(label: 'Money expected', kobo: plan.expectedRevenueKobo)),
            Expanded(
              child: _MoneyStat(
                label: 'Expected profit',
                kobo: plan.expectedProfitKobo,
                tone: plan.expectedProfitKobo >= 0
                    ? GitakoColors.success
                    : GitakoColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: GitakoSpacing.md),
        Container(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          decoration: BoxDecoration(
            color: GitakoColors.surface,
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: const [
                  Expanded(
                    child: Text('BREAK-EVEN PRICE',
                        style: TextStyle(fontSize: 10, letterSpacing: 0.6,
                            color: GitakoColors.textSecondary, fontWeight: FontWeight.w700)),
                  ),
                  Text('RETURN ON INVESTMENT',
                      style: TextStyle(fontSize: 10, letterSpacing: 0.6,
                          color: GitakoColors.textSecondary, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      plan.breakEvenUnitPriceKobo == null
                          ? '—'
                          : '${_fmtNaira(plan.breakEvenUnitPriceKobo!)}/kg',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (plan.roiPct != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: plan.roiPct! >= 0
                            ? const Color(0xFFE7F4EC)
                            : const Color(0xFFFBE9E5),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(plan.roiPct! >= 0 ? Icons.trending_up : Icons.trending_down,
                              size: 12,
                              color: plan.roiPct! >= 0 ? GitakoColors.success : GitakoColors.danger),
                          const SizedBox(width: 4),
                          Text('${plan.roiPct!.toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700,
                                color: plan.roiPct! >= 0 ? GitakoColors.success : GitakoColors.danger,
                              )),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MoneyStat extends StatelessWidget {
  const _MoneyStat({required this.label, required this.kobo, this.tone});
  final String label;
  final int kobo;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9, letterSpacing: 0.6,
              color: GitakoColors.textSecondary, fontWeight: FontWeight.w700,
            )),
        const SizedBox(height: 2),
        Text(
          _fmtNairaShort(kobo),
          style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: tone ?? GitakoColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ---------- Tabs ----------

class _Tabs extends StatelessWidget {
  const _Tabs({required this.current, required this.onTap});
  final _Tab current;
  final void Function(_Tab) onTap;

  @override
  Widget build(BuildContext context) {
    Widget chip(_Tab t, String label) {
      final selected = t == current;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          selectedColor: GitakoColors.textPrimary,
          backgroundColor: GitakoColors.surface,
          labelStyle: TextStyle(
            color: selected ? GitakoColors.textOnDark : GitakoColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: BorderSide(color: selected ? Colors.transparent : GitakoColors.border),
          ),
          onSelected: (_) => onTap(t),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, 0),
      child: Row(
        children: [
          chip(_Tab.budget, 'Budget'),
          chip(_Tab.calendar, 'Calendar'),
          chip(_Tab.expected, 'Expected'),
        ],
      ),
    );
  }
}

// ---------- Budget tab ----------

class _BudgetTab extends ConsumerWidget {
  const _BudgetTab({required this.enterprise});
  final db.Enterprise enterprise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(enterprisePlanProvider(enterprise.id));
    return planAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _Empty(message: 'Couldn’t load plan: $e'),
      data: (plan) {
        final unitNote = _budgetUnitNote(enterprise, plan.totalBudgetKobo);
        return Padding(
          padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, GitakoSpacing.sm,
              GitakoSpacing.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: GitakoColors.surface,
                  borderRadius: BorderRadius.circular(GitakoRadius.md),
                  border: Border.all(color: GitakoColors.border),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(GitakoSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Cost breakdown',
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                Text(
                                  '${plan.budgetLines.length} categories'
                                  '${unitNote != null ? ' · $unitNote' : ''}',
                                  style: const TextStyle(
                                      fontSize: 11, color: GitakoColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.add, size: 14),
                            label: const Text('Add'),
                            onPressed: plan.isLocked
                                ? null
                                : () => _addOrEdit(context, ref, plan, null),
                          ),
                        ],
                      ),
                    ),
                    if (plan.budgetLines.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: GitakoSpacing.lg, horizontal: GitakoSpacing.lg),
                        child: Text(
                          'No budget lines yet. Tap Add to estimate your costs '
                          '(land prep, seeds, fertilizer, labour…).',
                          style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
                        ),
                      )
                    else
                      for (final line in plan.budgetLines)
                        _BudgetLineTile(
                          line: line,
                          total: plan.totalBudgetKobo,
                          isLast: line == plan.budgetLines.last,
                          onTap: plan.isLocked
                              ? null
                              : () => _addOrEdit(context, ref, plan, line),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: GitakoSpacing.md),
              _ExpectedRevenueCard(plan: plan, enterprise: enterprise),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addOrEdit(
      BuildContext context, WidgetRef ref, EnterprisePlan plan, BudgetLine? existing) async {
    final farms = await ref.read(myFarmsProvider.future);
    if (farms.isEmpty) return;
    if (!context.mounted) return;
    final result = await showModalBottomSheet<BudgetLineEditorResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GitakoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: BudgetLineEditor(existing: existing),
      ),
    );
    if (result == null) return;
    final newLines = [...plan.budgetLines];
    if (result.delete && existing != null) {
      newLines.removeWhere((l) => l.id == existing.id);
    } else {
      final idx = newLines.indexWhere((l) => l.id == result.line!.id);
      if (idx >= 0) {
        newLines[idx] = result.line!;
      } else {
        newLines.add(result.line!);
      }
    }
    await ref.read(enterprisePlanApiProvider).patch(
      enterpriseId: enterprise.id,
      tenantId: farms.first.id,
      updates: {'budget_lines': [for (final l in newLines) l.toJson()]},
    );
    ref.invalidate(enterprisePlanProvider(enterprise.id));
  }
}

class _BudgetLineTile extends StatelessWidget {
  const _BudgetLineTile({
    required this.line,
    required this.total,
    required this.isLast,
    this.onTap,
  });
  final BudgetLine line;
  final int total;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : (line.plannedKobo / total).clamp(0.0, 1.0);
    return Material(
      color: GitakoColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: GitakoSpacing.md, vertical: GitakoSpacing.md),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isLast ? Colors.transparent : GitakoColors.divider,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: GitakoColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_iconFor(line.icon), size: 16, color: GitakoColors.textSecondary),
              ),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(line.label,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                        Text(_fmtNaira(line.plannedKobo),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              value: pct,
                              backgroundColor: GitakoColors.surfaceMuted,
                              valueColor: const AlwaysStoppedAnimation(GitakoColors.brandDeep),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 32,
                          child: Text(
                            '${(pct * 100).toStringAsFixed(0)}%',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontSize: 10, color: GitakoColors.textSecondary,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpectedRevenueCard extends ConsumerWidget {
  const _ExpectedRevenueCard({required this.plan, required this.enterprise});
  final EnterprisePlan plan;
  final db.Enterprise enterprise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCrop = enterprise.type == 'crop_cycle';
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Expected revenue',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              ),
              TextButton(
                onPressed: plan.isLocked
                    ? null
                    : () => _editRevenue(context, ref, plan, isCrop),
                child: const Text('Edit'),
              ),
            ],
          ),
          const Text('Yield × unit price',
              style: TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
          const SizedBox(height: GitakoSpacing.md),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Yield expected',
                  value: plan.expectedYieldKg == null
                      ? '—'
                      : isCrop
                          ? '${_fmtNumber(plan.expectedYieldKg!)} kg'
                          : '${_fmtNumber(plan.expectedYieldKg!)} kg total',
                  sub: plan.priceReference,
                ),
              ),
              Expanded(
                child: _Stat(
                  label: 'Unit price',
                  value: plan.expectedUnitPriceKobo == null
                      ? '—'
                      : '${_fmtNaira(plan.expectedUnitPriceKobo!)}/kg',
                  sub: plan.priceReference.isEmpty ? null : plan.priceReference,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editRevenue(
      BuildContext context, WidgetRef ref, EnterprisePlan plan, bool isCrop) async {
    final yieldCtrl = TextEditingController(
        text: plan.expectedYieldKg?.toStringAsFixed(0) ?? '');
    final priceCtrl = TextEditingController(
        text: plan.expectedUnitPriceKobo == null
            ? ''
            : (plan.expectedUnitPriceKobo! / 100).toStringAsFixed(0));
    final refCtrl = TextEditingController(text: plan.priceReference);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GitakoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(GitakoSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Expected revenue',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: GitakoSpacing.md),
                TextField(
                  controller: yieldCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Expected yield (kg)',
                    helperText: 'Total kg you expect to harvest / sell',
                  ),
                ),
                const SizedBox(height: GitakoSpacing.md),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Unit price (₦/kg)',
                  ),
                ),
                const SizedBox(height: GitakoSpacing.md),
                TextField(
                  controller: refCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Price reference (optional)',
                    helperText: 'e.g. Iseyin market average',
                  ),
                ),
                const SizedBox(height: GitakoSpacing.lg),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (saved != true) return;
    final farms = await ref.read(myFarmsProvider.future);
    if (farms.isEmpty) return;
    await ref.read(enterprisePlanApiProvider).patch(
      enterpriseId: enterprise.id,
      tenantId: farms.first.id,
      updates: {
        'expected_yield_kg': yieldCtrl.text.trim().isEmpty
            ? null
            : double.tryParse(yieldCtrl.text.trim()),
        'expected_unit_price_kobo': priceCtrl.text.trim().isEmpty
            ? null
            : ((double.tryParse(priceCtrl.text.trim()) ?? 0) * 100).round(),
        'price_reference': refCtrl.text.trim(),
      },
    );
    ref.invalidate(enterprisePlanProvider(enterprise.id));
  }
}

// ---------- Calendar tab ----------

class _CalendarTab extends ConsumerWidget {
  const _CalendarTab({required this.enterprise});
  final db.Enterprise enterprise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(seasonTasksForEnterpriseProvider(enterprise.id));
    return tasksAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _Empty(message: 'Couldn’t load calendar: $e'),
      data: (tasks) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
              GitakoSpacing.lg, GitakoSpacing.sm, GitakoSpacing.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Next14Days(tasks: tasks),
              const SizedBox(height: GitakoSpacing.md),
              _SeasonTimeline(enterprise: enterprise, tasks: tasks),
            ],
          ),
        );
      },
    );
  }
}

class _Next14Days extends StatelessWidget {
  const _Next14Days({required this.tasks});
  final List<SeasonTask> tasks;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(14, (i) {
      final d = DateTime(today.year, today.month, today.day).add(Duration(days: i));
      final count = tasks.where((t) =>
          t.targetDate.year == d.year &&
          t.targetDate.month == d.month &&
          t.targetDate.day == d.day).length;
      return _DaySlot(date: d, taskCount: count, isToday: i == 0);
    });

    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Next 14 days',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              Text(
                '${DateFormat.MMMd().format(days.first.date)} – ${DateFormat.MMMd().format(days.last.date)}',
                style: const TextStyle(
                    fontSize: 11, color: GitakoColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.sm),
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.85,
            children: [for (final s in days) _DayCell(slot: s)],
          ),
        ],
      ),
    );
  }
}

class _DaySlot {
  _DaySlot({required this.date, required this.taskCount, required this.isToday});
  final DateTime date;
  final int taskCount;
  final bool isToday;
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.slot});
  final _DaySlot slot;

  @override
  Widget build(BuildContext context) {
    final highlighted = slot.taskCount > 0 && !slot.isToday;
    final bg = slot.isToday
        ? GitakoColors.brandDeep
        : highlighted
            ? const Color(0xFFFCEFD8)
            : GitakoColors.surfaceMuted;
    final fg = slot.isToday
        ? GitakoColors.textOnDark
        : highlighted
            ? GitakoColors.warning
            : GitakoColors.textPrimary;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: slot.isToday
            ? null
            : Border.all(color: GitakoColors.border),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(DateFormat.E().format(slot.date).substring(0, 1),
              style: TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w600,
                  color: fg.withValues(alpha: 0.85))),
          Text('${slot.date.day}',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w800, color: fg)),
          Text(
            slot.taskCount == 0 ? '·' : '${slot.taskCount}',
            style: TextStyle(fontSize: 9, color: fg),
          ),
        ],
      ),
    );
  }
}

class _SeasonTimeline extends ConsumerWidget {
  const _SeasonTimeline({required this.enterprise, required this.tasks});
  final db.Enterprise enterprise;
  final List<SeasonTask> tasks;

  Future<String?> _tenantId(WidgetRef ref) async {
    final farms = await ref.read(myFarmsProvider.future);
    return farms.isEmpty ? null : farms.first.id;
  }

  void _refresh(WidgetRef ref) =>
      ref.invalidate(seasonTasksForEnterpriseProvider(enterprise.id));

  Future<void> _confirmRegenerate(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Regenerate schedule?'),
        content: const Text(
          'This will rebuild the task list based on the latest template. '
          'Tasks you have already completed or skipped will be kept, '
          'but other pending tasks will be replaced.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Regenerate'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final tid = await _tenantId(ref);
    if (tid == null) return;

    try {
      await ref.read(seasonTasksApiProvider).regenerate(enterprise.id, tid);
      _refresh(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Schedule regenerated.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: GitakoColors.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attrs = _decodeAttrs(enterprise.attrsJson);
    final anchorRaw = enterprise.type == 'crop_cycle'
        ? attrs['planting_date']
        : attrs['stocking_date'];
    final anchor = anchorRaw is String ? DateTime.tryParse(anchorRaw) : null;
    final dayNow = anchor == null ? null : DateTime.now().difference(anchor).inDays;
    final doneCount = tasks.where((t) => t.status == 'done').length;

    return Container(
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(GitakoSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Season tasks · $doneCount/${tasks.length} done',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const Text('Auto-generated — tap a task to act, or add your own',
                          style: TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20, color: GitakoColors.brandDeep),
                  tooltip: 'Regenerate schedule',
                  onPressed: () => _confirmRegenerate(context, ref),
                ),
                if (dayNow != null && dayNow >= 0)
                  _Pill(label: 'Day $dayNow', bg: GitakoColors.brandSoft, fg: GitakoColors.brandDeep),
              ],
            ),
          ),
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: GitakoSpacing.lg),
              child: Text(
                'No tasks yet. Set a planting date on the enterprise, or add a task '
                'below to start the schedule.',
                style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
              ),
            )
          else
            for (final t in tasks)
              _TaskRow(
                task: t,
                anchor: anchor,
                isLast: t == tasks.last,
                onTap: () => _showActions(context, ref, t),
              ),
          const Divider(height: 1),
          InkWell(
            onTap: () => _addTask(context, ref, anchor),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 18, color: GitakoColors.brandDeep),
                  SizedBox(width: 6),
                  Text('Add a task',
                      style: TextStyle(color: GitakoColors.brandDeep, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showActions(BuildContext context, WidgetRef ref, SeasonTask t) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(GitakoSpacing.md),
              child: Text('${_humanize(t.activityType)} — ${t.label}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            if (t.status != 'done')
              ListTile(
                leading: const Icon(Icons.check_circle_outline, color: GitakoColors.brandDeep),
                title: const Text('Mark done'),
                onTap: () => Navigator.pop(context, 'done'),
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: GitakoColors.danger),
              title: const Text('Delete', style: TextStyle(color: GitakoColors.danger)),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    final tenant = await _tenantId(ref);
    if (tenant == null) return;
    final api = ref.read(seasonTasksApiProvider);
    try {
      if (action == 'done') {
        await api.complete(t.id, tenant);
      } else if (action == 'delete') {
        await api.remove(t.id, tenant);
      } else if (action == 'edit' && context.mounted) {
        await _editTask(context, ref, t);
      }
      _refresh(ref);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t update the task — try again')),
        );
      }
    }
  }

  Future<void> _editTask(BuildContext context, WidgetRef ref, SeasonTask t) async {
    final result = await showDialog<_TaskEdit>(
      context: context,
      builder: (_) => _TaskEditDialog(
        initialLabel: t.label,
        initialDate: t.targetDate,
        initialActivityType: t.activityType,
      ),
    );
    if (result == null) return;
    final tenant = await _tenantId(ref);
    if (tenant == null) return;
    await ref.read(seasonTasksApiProvider).edit(
          id: t.id, tenantId: tenant,
          label: result.label, targetDate: result.date, activityType: result.activityType,
        );
  }

  Future<void> _addTask(BuildContext context, WidgetRef ref, DateTime? anchor) async {
    final result = await showDialog<_TaskEdit>(
      context: context,
      builder: (_) => _TaskEditDialog(
        initialLabel: '',
        initialDate: anchor != null && anchor.isAfter(DateTime.now()) ? anchor : DateTime.now(),
        initialActivityType: 'weeding',
      ),
    );
    if (result == null || !context.mounted) return;
    final tenant = await _tenantId(ref);
    if (tenant == null) return;
    try {
      await ref.read(seasonTasksApiProvider).add(
            tenantId: tenant,
            enterpriseId: enterprise.id,
            label: result.label,
            activityType: result.activityType,
            targetDate: result.date,
          );
      _refresh(ref);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t add the task — try again')),
        );
      }
    }
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.anchor,
    required this.isLast,
    required this.onTap,
  });
  final SeasonTask task;
  final DateTime? anchor;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDone = task.status == 'done';
    final isSkipped = task.status == 'skipped';
    final isOverdue = task.isOverdue;
    final isToday = DateUtils.isSameDay(task.targetDate, DateTime.now());
    final dayN = anchor == null ? null : task.targetDate.difference(anchor!).inDays;
    final accent = isOverdue
        ? GitakoColors.danger
        : isToday
            ? GitakoColors.brandDeep
            : GitakoColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isLast ? Colors.transparent : GitakoColors.divider,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              padding: const EdgeInsets.symmetric(vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? GitakoColors.brandSoft : GitakoColors.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                dayN == null ? '—' : 'D$dayN',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, color: accent),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: isDone ? GitakoColors.surfaceMuted : GitakoColors.brandSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isDone ? Icons.check : _iconForActivity(task.activityType),
                size: 14,
                color: isDone ? GitakoColors.textSecondary : GitakoColors.brandDeep,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_humanize(task.activityType)} — ${task.label}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13,
                      color: (isDone || isSkipped)
                          ? GitakoColors.textSecondary
                          : GitakoColors.textPrimary,
                      decoration: (isDone || isSkipped) ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Row(
                    children: [
                      Text(DateFormat.MMMd().format(task.targetDate),
                          style: const TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
                      if (task.assignedToLabel != null) ...[
                        const SizedBox(width: 6),
                        _Pill(label: task.assignedToLabel!,
                            bg: GitakoColors.surfaceMuted, fg: GitakoColors.textSecondary),
                      ],
                      if (isOverdue) ...[
                        const SizedBox(width: 6),
                        _Pill(label: 'Overdue', bg: const Color(0xFFFBE9E5), fg: GitakoColors.danger),
                      ],
                      if (isToday && !isDone) ...[
                        const SizedBox(width: 6),
                        _Pill(label: 'Today', bg: GitakoColors.brandSoft, fg: GitakoColors.brandDeep),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.more_vert, size: 18, color: GitakoColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Result of the add/edit task dialog.
class _TaskEdit {
  _TaskEdit(this.label, this.activityType, this.date);
  final String label;
  final String activityType;
  final DateTime date;
}

const _activityTypes = <String>[
  'land_prep', 'planting', 'weeding', 'fertilizing', 'spraying',
  'staking', 'scouting', 'harvesting', 'sale',
];

class _TaskEditDialog extends StatefulWidget {
  const _TaskEditDialog({
    required this.initialLabel,
    required this.initialDate,
    required this.initialActivityType,
  });
  final String initialLabel;
  final DateTime initialDate;
  final String initialActivityType;

  @override
  State<_TaskEditDialog> createState() => _TaskEditDialogState();
}

class _TaskEditDialogState extends State<_TaskEditDialog> {
  late final TextEditingController _label;
  late DateTime _date;
  late String _type;

  @override
  void initState() {
    super.initState();
    _label = TextEditingController(text: widget.initialLabel);
    _date = widget.initialDate;
    _type = _activityTypes.contains(widget.initialActivityType)
        ? widget.initialActivityType
        : 'weeding';
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialLabel.isEmpty ? 'Add task' : 'Edit task'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _label,
            decoration: const InputDecoration(labelText: 'Task name'),
          ),
          const SizedBox(height: GitakoSpacing.md),
          DropdownButtonFormField<String>(
            value: _type,
            decoration: const InputDecoration(labelText: 'Activity type'),
            items: [
              for (final t in _activityTypes)
                DropdownMenuItem(value: t, child: Text(_humanize(t))),
            ],
            onChanged: (v) => setState(() => _type = v ?? _type),
          ),
          const SizedBox(height: GitakoSpacing.md),
          Row(
            children: [
              Expanded(child: Text('Date: ${DateFormat.yMMMd().format(_date)}')),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 730)),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
                child: const Text('Change'),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final label = _label.text.trim();
            if (label.isEmpty) return;
            Navigator.pop(context, _TaskEdit(label, _type, _date));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// ---------- Expected tab (light v1) ----------

class _ExpectedTab extends ConsumerWidget {
  const _ExpectedTab({required this.enterprise});
  final db.Enterprise enterprise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(enterprisePlanProvider(enterprise.id));
    return planAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _Empty(message: '$e'),
      data: (plan) => Padding(
        padding: const EdgeInsets.fromLTRB(
            GitakoSpacing.lg, GitakoSpacing.sm, GitakoSpacing.lg, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(GitakoSpacing.md),
              decoration: BoxDecoration(
                color: GitakoColors.surface,
                borderRadius: BorderRadius.circular(GitakoRadius.md),
                border: Border.all(color: GitakoColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('What if prices change?',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: GitakoSpacing.sm),
                  for (final s in _scenarios(plan.expectedProfitKobo))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            child: Text(s.label,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                value: s.bar,
                                backgroundColor: GitakoColors.surfaceMuted,
                                valueColor: AlwaysStoppedAnimation(s.tone),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 96,
                            child: Text(
                              _fmtNaira(s.profitKobo),
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
            Container(
              padding: const EdgeInsets.all(GitakoSpacing.md),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF7F1),
                borderRadius: BorderRadius.circular(GitakoRadius.md),
                border: Border.all(color: const Color(0xFFBDD9C6)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: const BoxDecoration(
                      color: GitakoColors.success,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: GitakoSpacing.md),
                  Expanded(
                    child: Text(
                      plan.expectedProfitKobo >= 0
                          ? 'Profitable plan. At these prices and yield you would make '
                            '${_fmtNaira(plan.expectedProfitKobo)} profit.'
                          : 'Loss-making plan. At these prices and yield you would lose '
                            '${_fmtNaira(plan.expectedProfitKobo.abs())}. '
                            'Trim costs or lift the price target.',
                      style: const TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_Scenario> _scenarios(int baseProfitKobo) {
    final high = baseProfitKobo * 1.30;
    return [
      _Scenario(
        label: '-15%',
        profitKobo: (baseProfitKobo * 0.55).round(),
        bar: (baseProfitKobo * 0.55 / (high == 0 ? 1 : high)).clamp(0.0, 1.0).toDouble(),
        tone: GitakoColors.warning,
      ),
      _Scenario(
        label: 'Base',
        profitKobo: baseProfitKobo,
        bar: (baseProfitKobo / (high == 0 ? 1 : high)).clamp(0.0, 1.0).toDouble(),
        tone: GitakoColors.success,
      ),
      _Scenario(
        label: '+10%',
        profitKobo: high.round(),
        bar: 1.0,
        tone: GitakoColors.success,
      ),
    ];
  }
}

class _Scenario {
  _Scenario({required this.label, required this.profitKobo, required this.bar, required this.tone});
  final String label;
  final int profitKobo;
  final double bar;
  final Color tone;
}

// ---------- Lock CTA ----------

class _LockCta extends ConsumerWidget {
  const _LockCta({required this.enterprise});
  final db.Enterprise enterprise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(enterprisePlanProvider(enterprise.id));
    return planAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (plan) {
        final tasksAsync = ref.watch(seasonTasksForEnterpriseProvider(enterprise.id));
        final taskCount = tasksAsync.asData?.value.length ?? 0;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
              GitakoSpacing.lg, 0, GitakoSpacing.lg, GitakoSpacing.lg),
          child: Column(
            children: [
              FilledButton.icon(
                onPressed: () async {
                  final farms = await ref.read(myFarmsProvider.future);
                  if (farms.isEmpty) return;
                  await ref.read(enterprisePlanApiProvider).patch(
                    enterpriseId: enterprise.id,
                    tenantId: farms.first.id,
                    updates: {
                      'locked_at': plan.isLocked ? null : DateTime.now().toUtc().toIso8601String(),
                    },
                  );
                  ref.invalidate(enterprisePlanProvider(enterprise.id));
                },
                icon: Icon(plan.isLocked ? Icons.lock_open : Icons.check),
                label: Text(
                  plan.isLocked
                      ? 'Unlock plan to edit'
                      : 'Lock plan · $taskCount calendar tasks',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'You can adjust the plan any time — variance is tracked in Records.',
                style: TextStyle(fontSize: 11, color: GitakoColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------- shared bits ----------

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.sub});
  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                fontSize: 9, letterSpacing: 0.6,
                color: GitakoColors.textSecondary, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        if (sub != null && sub!.isNotEmpty)
          Text(sub!,
              style: const TextStyle(fontSize: 10, color: GitakoColors.textSecondary)),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(40)),
      child: Text(label,
          style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message, this.actionLabel, this.onAction});
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: GitakoColors.textSecondary)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: GitakoSpacing.lg),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(backgroundColor: GitakoColors.brandDeep),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------- helpers ----------

Map<String, dynamic> _decodeAttrs(String raw) {
  if (raw.isEmpty) return const {};
  try {
    final v = jsonDecode(raw);
    if (v is Map) return v.cast<String, dynamic>();
  } catch (_) {}
  return const {};
}

String _fmtNumber(num n) {
  return NumberFormat.decimalPattern().format(n);
}

String _fmtNaira(int kobo) {
  final naira = kobo / 100;
  return '₦${NumberFormat.decimalPattern().format(naira.round())}';
}

String _fmtNairaShort(int kobo) {
  final naira = kobo / 100;
  if (naira.abs() >= 1e9) return '₦${(naira / 1e9).toStringAsFixed(2)}b';
  if (naira.abs() >= 1e6) return '₦${(naira / 1e6).toStringAsFixed(2)}m';
  if (naira.abs() >= 1e3) return '₦${(naira / 1e3).toStringAsFixed(0)}k';
  return '₦${naira.round()}';
}

String _humanize(String type) {
  return type
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

IconData _iconFor(String name) {
  switch (name) {
    case 'tractor': return Icons.agriculture_outlined;
    case 'seed':    return Icons.science_outlined;
    case 'leaf':    return Icons.eco_outlined;
    case 'team':    return Icons.groups_outlined;
    case 'cart':    return Icons.local_shipping_outlined;
    case 'bag':     return Icons.shopping_bag_outlined;
    case 'sprout':  return Icons.grass;
    case 'chicken': return Icons.cruelty_free;
    case 'syringe': return Icons.medical_services_outlined;
    case 'scale':   return Icons.scale_outlined;
    case 'vet':     return Icons.local_hospital_outlined;
    case 'egg':     return Icons.egg_outlined;
    case 'water':   return Icons.water_drop_outlined;
  }
  return Icons.more_horiz;
}

IconData _iconForActivity(String type) {
  switch (type) {
    case 'land_prep': return Icons.agriculture_outlined;
    case 'planting': return Icons.grass;
    case 'fertilizing': return Icons.science_outlined;
    case 'weeding': return Icons.cut_outlined;
    case 'spraying': return Icons.water_drop_outlined;
    case 'harvesting': return Icons.eco;
    case 'vaccinate': return Icons.medical_services_outlined;
    case 'feed': return Icons.local_drink_outlined;
    case 'weigh': return Icons.scale_outlined;
  }
  return Icons.task_alt;
}
