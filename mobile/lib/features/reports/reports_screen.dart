import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/remote/season_tasks_api.dart';
import '../../data/repositories/enterprise_metrics_repository.dart';
import '../../data/repositories/enterprise_plan_repository.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../auth/active_tenant.dart';
import '../enterprises/enterprise_card.dart' show enterpriseVisual;

/// "How did it go?" — a per-enterprise plan-vs-actual season evaluation.
/// Modeled on /screens_download/mobile_evaluate/Evaluate _ *.png. Compares the
/// auto-generated plan (budget, expected revenue/profit/yield) against the
/// server-computed actuals (revenue, cost, margin, harvest/weight) + task
/// completion, then explains the variance. All inputs are already on-device.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, this.initialEnterpriseId});
  final String? initialEnterpriseId;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String? _enterpriseId;

  @override
  void initState() {
    super.initState();
    _enterpriseId = widget.initialEnterpriseId;
  }

  @override
  Widget build(BuildContext context) {
    final farm = ref.watch(activeFarmProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('How did it go?',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
      ),
      body: farm == null
          ? const Center(child: CircularProgressIndicator())
          : _Body(
              farmId: farm.id,
              enterpriseId: _enterpriseId,
              onPick: (id) => setState(() => _enterpriseId = id),
            ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.farmId, required this.enterpriseId, required this.onPick});
  final String farmId;
  final String? enterpriseId;
  final void Function(String) onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entsAsync = ref.watch(enterprisesByFarmProvider(farmId));
    return entsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (enterprises) {
        if (enterprises.isEmpty) {
          return _CenteredNote(
            icon: Icons.insights_outlined,
            title: 'Nothing to evaluate yet',
            body: 'Plan a season and record activities — then come back to see '
                'how your plan compared with reality.',
            actionLabel: 'Plan a season',
            onAction: () => context.push('/plan/new'),
          );
        }
        final current = enterpriseId != null
            ? enterprises.firstWhere((e) => e.id == enterpriseId,
                orElse: () => enterprises.first)
            : enterprises.first;
        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            if (enterprises.length > 1)
              _Switcher(enterprises: enterprises, selectedId: current.id, onPick: onPick),
            _Evaluation(enterprise: current),
          ],
        );
      },
    );
  }
}

/// Loads plan + metrics + tasks for one enterprise and renders the evaluation.
class _Evaluation extends ConsumerWidget {
  const _Evaluation({required this.enterprise});
  final Enterprise enterprise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(enterpriseMetricsProvider(enterprise.id));
    final planAsync = ref.watch(enterprisePlanProvider(enterprise.id));
    final tasks = ref.watch(seasonTasksForEnterpriseProvider(enterprise.id)).asData?.value
        ?? const <SeasonTask>[];

    if (metricsAsync.isLoading || planAsync.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final err = metricsAsync.error ?? planAsync.error;
    if (err != null) {
      return Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Text('Couldn’t load the evaluation: $err',
            style: const TextStyle(color: GitakoColors.danger)),
      );
    }
    final m = metricsAsync.requireValue;
    final plan = planAsync.requireValue;
    final done = tasks.where((t) => t.status == 'done').length;
    final eval = _Eval.from(enterprise, m, plan, done, tasks.length);

    return Padding(
      padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, GitakoSpacing.sm, GitakoSpacing.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Hero(eval: eval, onShare: () => _share(context, eval)),
          if (!eval.hasActuals) ...[
            const SizedBox(height: GitakoSpacing.md),
            _Card(
              child: Row(
                children: [
                  const Icon(Icons.timeline_outlined, color: GitakoColors.brandDeep),
                  const SizedBox(width: GitakoSpacing.md),
                  Expanded(
                    child: Text(
                      'Your plan is set — these are your targets. As you record '
                      'activities and money, the actuals fill in beside each plan figure.',
                      style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: GitakoSpacing.lg),
          const Text('The whole story',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          Text(eval.storySubtitle,
              style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
          const SizedBox(height: GitakoSpacing.sm),
          _StoryCard(rows: eval.rows),
          if (eval.hasActuals) ...[
            const SizedBox(height: GitakoSpacing.lg),
            const Text('Why it went off track',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: GitakoSpacing.sm),
            if (eval.drivers.isEmpty)
              _Card(
                child: Row(
                  children: const [
                    Icon(Icons.check_circle_outline, color: GitakoColors.success),
                    SizedBox(width: GitakoSpacing.md),
                    Expanded(
                      child: Text('On track — no major variances against your plan.',
                          style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
                    ),
                  ],
                ),
              )
            else
              for (final d in eval.drivers) ...[
                _DriverCard(driver: d),
                const SizedBox(height: GitakoSpacing.sm),
              ],
          ],
        ],
      ),
    );
  }

  Future<void> _share(BuildContext context, _Eval e) async {
    await Clipboard.setData(ClipboardData(text: e.shareText));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Summary copied to clipboard')),
      );
    }
  }
}

// ───────────────────────── Evaluation model ─────────────────────────

class _StoryItem {
  _StoryItem({
    required this.label,
    required this.icon,
    required this.actualText,
    required this.planText,
    required this.deltaText,
    required this.good,
    this.highlight = false,
  });
  final String label;
  final IconData icon;
  final String actualText;
  final String planText;
  final String deltaText;
  final bool good;
  final bool highlight;
}

class _Driver {
  _Driver({required this.title, required this.detail, required this.icon, this.impactKobo});
  final String title;
  final String detail;
  final IconData icon;
  final int? impactKobo; // signed; null = qualitative (no money)
}

class _Eval {
  _Eval({
    required this.title,
    required this.statusPill,
    required this.plannedRevenueKobo,
    required this.actualRevenueKobo,
    required this.storySubtitle,
    required this.rows,
    required this.drivers,
    required this.hasActuals,
  });

  final String title;
  final String statusPill;
  final int plannedRevenueKobo;
  final int actualRevenueKobo;
  final String storySubtitle;
  final List<_StoryItem> rows;
  final List<_Driver> drivers;
  final bool hasActuals;

  int get revenueDeltaKobo => actualRevenueKobo - plannedRevenueKobo;

  String get shareText {
    final b = StringBuffer()
      ..writeln('$title — how did it go?')
      ..writeln('Planned to make ${_money(plannedRevenueKobo)}, '
          'actually made ${_money(actualRevenueKobo)}.');
    for (final r in rows) {
      b.writeln('• ${r.label}: ${r.actualText} (plan ${r.planText})');
    }
    return b.toString().trim();
  }

  static _Eval from(
      Enterprise e, EnterpriseMetrics m, EnterprisePlan plan, int tasksDone, int tasksTotal) {
    final isCrop = m.type == 'crop_cycle';
    final isFlock = m.type == 'flock';

    final actualCost = m.totalCostKobo;
    final planCost = plan.totalBudgetKobo;
    final actualRevenue = m.grossRevenueKobo;
    final planRevenue = plan.expectedRevenueKobo;
    final actualProfit = m.grossMarginKobo;
    final planProfit = plan.expectedProfitKobo;

    // Yield / weight (units differ by type).
    final ({String actual, String plan, double? actualV, double? planV, String unit}) yieldRow;
    if (isFlock) {
      final aKg = (m.latestAvgWeightG ?? 0) / 1000;
      final pKg = (m.targetMarketWeightG ?? 0) / 1000;
      yieldRow = (
        actual: aKg > 0 ? '${aKg.toStringAsFixed(2)} kg/bird' : '—',
        plan: pKg > 0 ? '${pKg.toStringAsFixed(2)} kg/bird' : '—',
        actualV: aKg, planV: pKg, unit: 'kg/bird',
      );
    } else {
      final aKg = m.harvestKg ?? 0;
      final pKg = plan.expectedYieldKg ?? 0;
      yieldRow = (
        actual: aKg > 0 ? _weight(aKg) : '—',
        plan: pKg > 0 ? _weight(pKg) : '—',
        actualV: aKg, planV: pKg, unit: 'kg',
      );
    }

    final hasActuals = actualRevenue > 0 || actualCost > 0 ||
        (m.harvestKg ?? 0) > 0 || (m.latestAvgWeightG ?? 0) > 0;

    // An actual is "known" once something has been recorded for it; until then
    // we show "—" against the plan rather than a misleading ₦0 / huge delta.
    final costKnown = actualCost > 0;
    final revenueKnown = actualRevenue > 0;
    final yieldKnown = (yieldRow.actualV ?? 0) > 0;
    final profitKnown = costKnown || revenueKnown;

    final rows = <_StoryItem>[
      _StoryItem(
        label: 'Money to spend',
        icon: Icons.account_balance_wallet_outlined,
        actualText: costKnown ? _money(actualCost) : '—',
        planText: _money(planCost),
        deltaText: costKnown ? _signedMoney(actualCost - planCost) : '—',
        good: actualCost <= planCost, // under budget is good
      ),
      _StoryItem(
        label: isFlock ? 'Bird weight at sale' : 'Harvest',
        icon: isFlock ? Icons.scale_outlined : Icons.agriculture_outlined,
        actualText: yieldKnown ? yieldRow.actual : '—',
        planText: yieldRow.plan,
        deltaText: (yieldKnown && (yieldRow.planV ?? 0) > 0)
            ? _signedYield(yieldRow.actualV! - yieldRow.planV!, yieldRow.unit)
            : '—',
        good: (yieldRow.actualV ?? 0) >= (yieldRow.planV ?? 0),
      ),
      _StoryItem(
        label: 'Money expected',
        icon: Icons.trending_up,
        actualText: revenueKnown ? _money(actualRevenue) : '—',
        planText: _money(planRevenue),
        deltaText: revenueKnown ? _signedMoney(actualRevenue - planRevenue) : '—',
        good: actualRevenue >= planRevenue,
      ),
      _StoryItem(
        label: 'Profit',
        icon: Icons.savings_outlined,
        actualText: profitKnown ? _money(actualProfit) : '—',
        planText: _money(planProfit),
        deltaText: profitKnown ? _signedMoney(actualProfit - planProfit) : '—',
        good: actualProfit >= planProfit,
        highlight: true,
      ),
    ];

    // ---- Variance drivers ----
    final drivers = <_Driver>[];
    final price = plan.expectedUnitPriceKobo ?? 0;

    if (isCrop && price > 0 && (plan.expectedYieldKg ?? 0) > 0) {
      // Decompose revenue variance into yield effect + price effect.
      final planYield = plan.expectedYieldKg!;
      final actualYield = m.harvestKg ?? 0;
      final yieldImpact = ((actualYield - planYield) * price).round();
      if (yieldKnown && _material(yieldImpact, planRevenue)) {
        drivers.add(_Driver(
          title: yieldImpact >= 0 ? 'Harvest beat target' : 'Harvest below target',
          detail: 'Got ${_weight(actualYield)} vs ${_weight(planYield)} planned.',
          icon: Icons.agriculture_outlined,
          impactKobo: yieldImpact,
        ));
      }
      if (actualYield > 0 && actualRevenue > 0) {
        final actualPrice = actualRevenue / actualYield;
        final priceImpact = ((actualPrice - price) * actualYield).round();
        if (_material(priceImpact, planRevenue)) {
          drivers.add(_Driver(
            title: priceImpact >= 0 ? 'Sold above expected price' : 'Sold below expected price',
            detail: 'Got ${_money((actualPrice).round())}/kg vs '
                '${_money(price)}/kg planned.',
            icon: Icons.sell_outlined,
            impactKobo: priceImpact,
          ));
        }
      }
    } else {
      // Non-crop: single revenue variance line.
      final revImpact = actualRevenue - planRevenue;
      if (revenueKnown && _material(revImpact, planRevenue)) {
        drivers.add(_Driver(
          title: revImpact >= 0 ? 'Revenue beat plan' : 'Revenue below plan',
          detail: 'Made ${_money(actualRevenue)} vs ${_money(planRevenue)} planned.',
          icon: Icons.trending_up,
          impactKobo: revImpact,
        ));
      }
    }

    final costImpact = planCost - actualCost; // saving is positive
    if (costKnown && _material(costImpact, planCost)) {
      drivers.add(_Driver(
        title: costImpact >= 0 ? 'Came in under budget' : 'Spent more than planned',
        detail: 'Spent ${_money(actualCost)} vs ${_money(planCost)} budgeted.',
        icon: Icons.account_balance_wallet_outlined,
        impactKobo: costImpact,
      ));
    }

    // Flock health drivers (qualitative — money already in revenue/cost lines).
    if (isFlock) {
      final mort = m.mortalityPct, mortTarget = m.targetMortalityPct;
      if (mort != null && mortTarget != null && mort > mortTarget) {
        drivers.add(_Driver(
          title: 'Higher mortality than plan',
          detail: '${mort.toStringAsFixed(1)}% lost vs ${mortTarget.toStringAsFixed(0)}% target.',
          icon: Icons.warning_amber_rounded,
        ));
      }
      final fcr = m.fcr, fcrTarget = m.targetFcr;
      if (fcr != null && fcr > 0 && fcrTarget != null && fcr > fcrTarget * 1.02) {
        drivers.add(_Driver(
          title: 'Feed conversion worse than plan',
          detail: 'FCR ${fcr.toStringAsFixed(2)} vs ${fcrTarget.toStringAsFixed(2)} target.',
          icon: Icons.bakery_dining_outlined,
        ));
      }
    }

    // Money drivers first (by |impact|), then qualitative ones; cap at 4.
    drivers.sort((a, b) {
      final ai = a.impactKobo, bi = b.impactKobo;
      if (ai == null && bi == null) return 0;
      if (ai == null) return 1;
      if (bi == null) return -1;
      return bi.abs().compareTo(ai.abs());
    });
    final topDrivers = drivers.take(4).toList();

    final name = (m.name?.isNotEmpty ?? false) ? m.name! : e.name;
    final lifecycle = switch (m.lifecycleState) {
      'completed' => 'Season complete',
      'planned' => 'Planned',
      _ => 'In progress',
    };

    return _Eval(
      title: name,
      statusPill: '$lifecycle · $name',
      plannedRevenueKobo: planRevenue,
      actualRevenueKobo: actualRevenue,
      storySubtitle: '${_duration(m)} · $tasksDone of $tasksTotal activities completed',
      rows: rows,
      drivers: topDrivers,
      hasActuals: hasActuals,
    );
  }

  static bool _material(int kobo, int reference) {
    if (kobo == 0) return false;
    if (kobo.abs() >= 500000) return true; // ≥ ₦5,000
    return reference > 0 && kobo.abs() >= reference * 0.02;
  }

  static String _duration(EnterpriseMetrics m) {
    if (m.type == 'flock' && (m.cycleLength ?? 0) > 0) {
      return '${(m.cycleLength! / 7).round()}-week batch';
    }
    final planted = DateTime.tryParse(m.plantingDate ?? '');
    if (planted != null) {
      final days = DateTime.now().difference(planted).inDays;
      if (days > 0) return '$days-day season';
    }
    if ((m.daysOnFeed ?? 0) > 0) return '${m.daysOnFeed}-day season';
    return 'This season';
  }
}

// ───────────────────────── Widgets ─────────────────────────

class _Hero extends StatelessWidget {
  const _Hero({required this.eval, required this.onShare});
  final _Eval eval;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final over = eval.revenueDeltaKobo >= 0;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [GitakoColors.surface, GitakoColors.brandSoft],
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
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: GitakoColors.brandSoft,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(eval.statusPill,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: GitakoColors.brandDeep, fontSize: 11, fontWeight: FontWeight.w700,
                      )),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onShare,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.ios_share, size: 18, color: GitakoColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          if (eval.hasActuals) ...[
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 21, height: 1.35, color: GitakoColors.textPrimary,
                  letterSpacing: -0.3),
                children: [
                  const TextSpan(text: 'You planned to make '),
                  TextSpan(text: _money(eval.plannedRevenueKobo),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const TextSpan(text: '. You actually made '),
                  TextSpan(text: _money(eval.actualRevenueKobo),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${_money(eval.revenueDeltaKobo.abs())} ${over ? 'over target' : 'under target'}',
              style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700,
                color: over ? GitakoColors.success : GitakoColors.warning,
              ),
            ),
          ] else ...[
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 21, height: 1.35, color: GitakoColors.textPrimary,
                  letterSpacing: -0.3),
                children: [
                  const TextSpan(text: "You're planning to make "),
                  TextSpan(text: _money(eval.plannedRevenueKobo),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const TextSpan(text: ' this season.'),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Text('Record sales & costs to track your actuals against this plan.',
                style: TextStyle(fontSize: 13, color: GitakoColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.rows});
  final List<_StoryItem> rows;
  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _StoryRow(item: rows[i]),
          ],
        ],
      ),
    );
  }
}

class _StoryRow extends StatelessWidget {
  const _StoryRow({required this.item});
  final _StoryItem item;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: item.highlight ? const Color(0xFFEAF4EC) : Colors.transparent,
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: GitakoColors.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, size: 18, color: GitakoColors.textPrimary),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label,
                    style: const TextStyle(
                        fontSize: 11, color: GitakoColors.textSecondary,
                        fontWeight: FontWeight.w600)),
                Text(item.actualText,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                Text('plan ${item.planText}',
                    style: const TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
              ],
            ),
          ),
          _DeltaChip(text: item.deltaText, good: item.good),
        ],
      ),
    );
  }
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.text, required this.good});
  final String text;
  final bool good;
  @override
  Widget build(BuildContext context) {
    if (text == '—') return const SizedBox.shrink();
    final color = good ? GitakoColors.success : GitakoColors.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(good ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: color),
          const SizedBox(width: 2),
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.driver});
  final _Driver driver;
  @override
  Widget build(BuildContext context) {
    final impact = driver.impactKobo;
    final positive = (impact ?? 0) >= 0;
    final color = positive ? GitakoColors.success : GitakoColors.danger;
    return _Card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: (impact == null ? GitakoColors.warning : color).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(driver.icon, size: 18,
                color: impact == null ? GitakoColors.warning : color),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(driver.title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 2),
                Text(driver.detail,
                    style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          if (impact != null) ...[
            const SizedBox(width: 8),
            Text(_signedMoney(impact),
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: color)),
          ],
        ],
      ),
    );
  }
}

class _Switcher extends StatelessWidget {
  const _Switcher({required this.enterprises, required this.selectedId, required this.onPick});
  final List<Enterprise> enterprises;
  final String selectedId;
  final void Function(String) onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, GitakoSpacing.sm, GitakoSpacing.lg, 0),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: enterprises.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final e = enterprises[i];
            final selected = e.id == selectedId;
            final vis = enterpriseVisual(e.type);
            return ChoiceChip(
              avatar: Icon(vis.icon, size: 16,
                  color: selected ? GitakoColors.textOnDark : vis.fg),
              label: Text(e.name),
              selected: selected,
              showCheckmark: false,
              selectedColor: GitakoColors.brandDeep,
              labelStyle: TextStyle(
                color: selected ? GitakoColors.textOnDark : GitakoColors.textPrimary,
                fontWeight: FontWeight.w600, fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
                side: BorderSide(color: selected ? Colors.transparent : GitakoColors.border),
              ),
              onSelected: (_) => onPick(e.id),
            );
          },
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});
  final Widget child;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: child,
    );
  }
}

class _CenteredNote extends StatelessWidget {
  const _CenteredNote({
    required this.icon, required this.title, required this.body,
    this.actionLabel, this.onAction,
  });
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: GitakoColors.textSecondary),
            const SizedBox(height: GitakoSpacing.md),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 6),
            Text(body, textAlign: TextAlign.center,
                style: const TextStyle(color: GitakoColors.textSecondary)),
            if (actionLabel != null) ...[
              const SizedBox(height: GitakoSpacing.lg),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Formatting ─────────────────────────

String _money(int kobo) => '₦${NumberFormat('#,##0').format(kobo / 100)}';

String _signedMoney(int kobo) =>
    '${kobo >= 0 ? '+' : '−'}₦${NumberFormat('#,##0').format(kobo.abs() / 100)}';

String _signedYield(double v, String unit) {
  final sign = v >= 0 ? '+' : '−';
  if (unit == 'kg/bird') return '$sign${v.abs().toStringAsFixed(2)} kg/bird';
  // total weight: show tonnes when large
  final abs = v.abs();
  if (abs >= 1000) return '$sign${(abs / 1000).toStringAsFixed(1)}t';
  return '$sign${abs.toStringAsFixed(0)} kg';
}

String _weight(double kg) =>
    kg >= 1000 ? '${(kg / 1000).toStringAsFixed(1)} t' : '${NumberFormat('#,##0').format(kg)} kg';
