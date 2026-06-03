import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/api_client.dart';
import 'farm_repository.dart';

/// One point on a flock's actual-vs-target weight curve.
class WeightPoint {
  const WeightPoint({required this.day, this.actualG, this.targetG});
  final int day;
  final int? actualG;
  final int? targetG;

  factory WeightPoint.fromJson(Map<String, dynamic> j) => WeightPoint(
        day: (j['day'] as num?)?.toInt() ?? 0,
        actualG: (j['actual_g'] as num?)?.toInt(),
        targetG: (j['target_g'] as num?)?.toInt(),
      );
}

/// Mirrors the server's /api/enterprises/{id}/metrics shape. Fields are
/// nullable because the same endpoint serves crops + flocks + herds + ponds +
/// processing lines — only the relevant subset is populated for each.
class EnterpriseMetrics {
  EnterpriseMetrics({
    required this.enterpriseId,
    this.name,
    required this.type,
    required this.lifecycleState,
    required this.marginStatus,
    required this.grossRevenueKobo,
    required this.totalCostKobo,
    required this.grossMarginKobo,
    // crop-specific
    this.crop,
    this.variety,
    this.plantingDate,
    this.areaHa,
    this.harvestKg,
    this.yieldKgPerHa,
    // flock-specific
    this.kind,
    this.batchId,
    this.stockingDate,
    this.initialBirdCount,
    this.currentCount,
    this.mortalityCount,
    this.mortalityPct,
    this.totalFeedKg,
    this.latestAvgWeightG,
    this.totalWeightG,
    this.fcr,
    this.daysOnFeed,
    this.projectedMarketWeightG,
    // broiler detail (breed standards + projections)
    this.placedDate,
    this.cycleDay,
    this.cycleLength,
    this.targetFcr,
    this.targetMortalityPct,
    this.targetMarketWeightG,
    this.weightSeries = const [],
    this.projectedRevenueKobo,
    this.projectedProfitKobo,
    this.planDeltaKobo,
    this.insight,
    // herd-specific
    this.species,
    this.breed,
    this.acquisitionDate,
    this.initialHerdSize,
    this.birthsCount,
    this.weaningsCount,
    this.matingsCount,
    this.latestAvgWeightKg,
    this.avgDailyGainKg,
    this.daysOnFarm,
    // pond-specific
    this.pondType,
    this.initialFingerlingCount,
    this.survivalPct,
    this.daysInCulture,
    // processing-specific
    this.process,
    this.inputItem,
    this.outputItem,
    this.runsCount,
    this.totalInputKg,
    this.totalOutputKg,
    this.yieldRatio,
  });

  final String enterpriseId;
  final String? name;
  final String type;
  final String lifecycleState;
  final String marginStatus; // 'actual' | 'projected'
  final int grossRevenueKobo;
  final int totalCostKobo;
  final int grossMarginKobo;

  // crop
  final String? crop;
  final String? variety;
  final String? plantingDate;
  final double? areaHa;
  final double? harvestKg;
  final double? yieldKgPerHa;

  // flock
  final String? kind;
  final String? batchId;
  final String? stockingDate;
  final int? initialBirdCount;
  final int? currentCount;
  final int? mortalityCount;
  final double? mortalityPct;
  final double? totalFeedKg;
  final double? latestAvgWeightG;
  final double? totalWeightG;
  final double? fcr;
  final int? daysOnFeed;
  final double? projectedMarketWeightG;

  // broiler detail
  final String? placedDate;
  final int? cycleDay;
  final int? cycleLength;
  final double? targetFcr;
  final double? targetMortalityPct;
  final int? targetMarketWeightG;
  final List<WeightPoint> weightSeries;
  final int? projectedRevenueKobo;
  final int? projectedProfitKobo;
  final int? planDeltaKobo;
  final String? insight;

  // herd
  final String? species;
  final String? breed;
  final String? acquisitionDate;
  final int? initialHerdSize;
  final int? birthsCount;
  final int? weaningsCount;
  final int? matingsCount;
  final double? latestAvgWeightKg;
  final double? avgDailyGainKg;
  final int? daysOnFarm;

  // pond
  final String? pondType;
  final int? initialFingerlingCount;
  final double? survivalPct;
  final int? daysInCulture;

  // processing
  final String? process;
  final String? inputItem;
  final String? outputItem;
  final int? runsCount;
  final double? totalInputKg;
  final double? totalOutputKg;
  final double? yieldRatio;

  factory EnterpriseMetrics.fromJson(Map<String, dynamic> j) {
    double? d(String k) => (j[k] as num?)?.toDouble();
    int? i(String k) => (j[k] as num?)?.toInt();
    final targets = (j['targets'] as Map?)?.cast<String, dynamic>() ?? const {};
    final series = (j['weight_series'] as List?)
            ?.map((e) => WeightPoint.fromJson((e as Map).cast<String, dynamic>()))
            .toList() ??
        const <WeightPoint>[];
    return EnterpriseMetrics(
      enterpriseId: j['enterprise_id'] as String,
      name: j['name'] as String?,
      type: j['type'] as String,
      lifecycleState: j['lifecycle_state'] as String? ?? 'active',
      marginStatus: j['margin_status'] as String? ?? 'projected',
      grossRevenueKobo: (j['gross_revenue_kobo'] as num?)?.toInt() ?? 0,
      totalCostKobo: (j['total_cost_kobo'] as num?)?.toInt() ?? 0,
      grossMarginKobo: (j['gross_margin_kobo'] as num?)?.toInt() ?? 0,
      crop: j['crop'] as String?,
      variety: j['variety'] as String?,
      plantingDate: j['planting_date'] as String?,
      areaHa: d('area_ha'),
      harvestKg: d('harvest_kg'),
      yieldKgPerHa: d('yield_kg_per_ha'),
      kind: j['kind'] as String?,
      batchId: j['batch_id'] as String?,
      stockingDate: j['stocking_date'] as String?,
      initialBirdCount: i('initial_bird_count'),
      currentCount: i('current_count'),
      mortalityCount: i('mortality_count'),
      mortalityPct: d('mortality_pct'),
      totalFeedKg: d('total_feed_kg'),
      latestAvgWeightG: d('latest_avg_weight_g'),
      totalWeightG: d('total_weight_g'),
      fcr: d('fcr'),
      daysOnFeed: i('days_on_feed'),
      projectedMarketWeightG: d('projected_market_weight_g'),
      placedDate: j['placed_date'] as String?,
      cycleDay: i('cycle_day'),
      cycleLength: i('cycle_length'),
      targetFcr: (targets['fcr'] as num?)?.toDouble(),
      targetMortalityPct: (targets['mortality_pct'] as num?)?.toDouble(),
      targetMarketWeightG: (targets['market_weight_g'] as num?)?.toInt(),
      weightSeries: series,
      projectedRevenueKobo: i('projected_revenue_kobo'),
      projectedProfitKobo: i('projected_profit_kobo'),
      planDeltaKobo: i('plan_delta_kobo'),
      insight: j['insight'] as String?,
      species: j['species'] as String?,
      breed: j['breed'] as String?,
      acquisitionDate: j['acquisition_date'] as String?,
      initialHerdSize: i('initial_herd_size'),
      birthsCount: i('births_count'),
      weaningsCount: i('weanings_count'),
      matingsCount: i('matings_count'),
      latestAvgWeightKg: d('latest_avg_weight_kg'),
      avgDailyGainKg: d('avg_daily_gain_kg'),
      daysOnFarm: i('days_on_farm'),
      pondType: j['pond_type'] as String?,
      initialFingerlingCount: i('initial_fingerling_count'),
      survivalPct: d('survival_pct'),
      daysInCulture: i('days_in_culture'),
      process: j['process'] as String?,
      inputItem: j['input_item'] as String?,
      outputItem: j['output_item'] as String?,
      runsCount: i('runs_count'),
      totalInputKg: d('total_input_kg'),
      totalOutputKg: d('total_output_kg'),
      yieldRatio: d('yield_ratio'),
    );
  }
}

final enterpriseMetricsProvider =
    FutureProvider.family<EnterpriseMetrics, String>((ref, enterpriseId) async {
  final farms = await ref.watch(myFarmsProvider.future);
  if (farms.isEmpty) {
    throw StateError('No active farm — cannot fetch enterprise metrics.');
  }
  final dio = ref.read(dioProvider);
  final resp = await dio.get(
    '/api/enterprises/$enterpriseId/metrics',
    options: Options(headers: {'X-Tenant-Id': farms.first.id}),
  );
  return EnterpriseMetrics.fromJson(resp.data as Map<String, dynamic>);
});
