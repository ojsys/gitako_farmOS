import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/api_client.dart';
import '../sync/sync_engine.dart';
import 'farm_repository.dart';

/// One budget line on an EnterprisePlan.
class BudgetLine {
  const BudgetLine({
    required this.id,
    required this.label,
    required this.plannedKobo,
    this.icon = 'more',
  });

  final String id;
  final String label;
  final String icon;
  final int plannedKobo;

  factory BudgetLine.fromJson(Map<String, dynamic> j) => BudgetLine(
        id: j['id'] as String,
        label: j['label'] as String,
        icon: (j['icon'] as String?) ?? 'more',
        plannedKobo: (j['planned_kobo'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'icon': icon,
        'planned_kobo': plannedKobo,
      };

  BudgetLine copyWith({String? label, String? icon, int? plannedKobo}) =>
      BudgetLine(
        id: id,
        label: label ?? this.label,
        icon: icon ?? this.icon,
        plannedKobo: plannedKobo ?? this.plannedKobo,
      );
}

class EnterprisePlan {
  EnterprisePlan({
    required this.enterpriseId,
    required this.budgetLines,
    required this.totalBudgetKobo,
    required this.expectedRevenueKobo,
    required this.expectedProfitKobo,
    required this.isLocked,
    this.expectedYieldKg,
    this.expectedUnitPriceKobo,
    this.priceReference = '',
    this.notes = '',
    this.breakEvenUnitPriceKobo,
    this.roiPct,
    this.lockedAt,
  });

  final String enterpriseId;
  final List<BudgetLine> budgetLines;
  final double? expectedYieldKg;
  final int? expectedUnitPriceKobo;
  final String priceReference;
  final String notes;
  final int totalBudgetKobo;
  final int expectedRevenueKobo;
  final int expectedProfitKobo;
  final int? breakEvenUnitPriceKobo;
  final double? roiPct;
  final bool isLocked;
  final DateTime? lockedAt;

  factory EnterprisePlan.fromJson(Map<String, dynamic> j) => EnterprisePlan(
        enterpriseId: j['enterprise'] as String,
        budgetLines: [
          for (final line in (j['budget_lines'] as List? ?? []))
            BudgetLine.fromJson((line as Map).cast<String, dynamic>()),
        ],
        expectedYieldKg: _asDouble(j['expected_yield_kg']),
        expectedUnitPriceKobo: (j['expected_unit_price_kobo'] as num?)?.toInt(),
        priceReference: (j['price_reference'] as String?) ?? '',
        notes: (j['notes'] as String?) ?? '',
        totalBudgetKobo: (j['total_budget_kobo'] as num?)?.toInt() ?? 0,
        expectedRevenueKobo: (j['expected_revenue_kobo'] as num?)?.toInt() ?? 0,
        expectedProfitKobo: (j['expected_profit_kobo'] as num?)?.toInt() ?? 0,
        breakEvenUnitPriceKobo: (j['break_even_unit_price_kobo'] as num?)?.toInt(),
        roiPct: (j['roi_pct'] as num?)?.toDouble(),
        isLocked: (j['is_locked'] as bool?) ?? false,
        lockedAt: j['locked_at'] == null ? null : DateTime.tryParse(j['locked_at'] as String),
      );
}

double? _asDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

class EnterprisePlanApi {
  EnterprisePlanApi(this._ref);
  final Ref _ref;

  Future<EnterprisePlan> fetch({required String enterpriseId, required String tenantId}) async {
    final resp = await _ref.read(dioProvider).get(
      '/api/enterprises/$enterpriseId/plan/',
      options: Options(headers: {'X-Tenant-Id': tenantId}),
    );
    return EnterprisePlan.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<EnterprisePlan> patch({
    required String enterpriseId,
    required String tenantId,
    required Map<String, dynamic> updates,
  }) async {
    final resp = await _ref.read(dioProvider).patch(
      '/api/enterprises/$enterpriseId/plan/',
      data: updates,
      options: Options(headers: {'X-Tenant-Id': tenantId}),
    );
    return EnterprisePlan.fromJson(resp.data as Map<String, dynamic>);
  }
}

final enterprisePlanApiProvider = Provider((ref) => EnterprisePlanApi(ref));

final enterprisePlanProvider =
    FutureProvider.family<EnterprisePlan, String>((ref, enterpriseId) async {
  final farms = await ref.watch(myFarmsProvider.future);
  if (farms.isEmpty) {
    throw StateError('No active farm — cannot fetch plan.');
  }
  final api = ref.read(enterprisePlanApiProvider);
  final tenantId = farms.first.id;
  try {
    return await api.fetch(enterpriseId: enterpriseId, tenantId: tenantId);
  } on DioException catch (e) {
    // A freshly-created season exists only on-device until it syncs; the plan
    // (computed server-side, incl. the auto-generated budget) 404s until then.
    // Push the outbox, then retry once.
    if (e.response?.statusCode == 404) {
      try {
        await ref.read(syncEngineProvider).requestSync();
      } catch (_) {/* offline — surface the original 404 below */}
      return api.fetch(enterpriseId: enterpriseId, tenantId: tenantId);
    }
    rethrow;
  }
});
