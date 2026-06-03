import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/api_client.dart';
import 'farm_repository.dart';

/// Planned-task row from /api/planned-tasks. Pure value object; not stored
/// locally — recomputed on every fetch since the calendar is cheap to derive
/// server-side and we want it always-fresh per recorded activity.
class PlannedTask {
  PlannedTask({
    required this.enterpriseId,
    required this.enterpriseName,
    required this.enterpriseType,
    required this.activityType,
    required this.label,
    required this.notes,
    required this.targetDate,
    required this.status,
    required this.source,
  });

  final String enterpriseId;
  final String enterpriseName;
  final String enterpriseType; // 'crop_cycle' | 'flock'
  final String activityType;
  final String label;
  final String notes;
  final DateTime targetDate;
  /// 'done' | 'overdue' | 'pending'
  final String status;
  /// 'crop_calendar' | 'vaccination_schedule'
  final String source;

  factory PlannedTask.fromJson(Map<String, dynamic> j) => PlannedTask(
        enterpriseId: j['enterprise_id'] as String,
        enterpriseName: j['enterprise_name'] as String,
        enterpriseType: j['enterprise_type'] as String,
        activityType: j['activity_type'] as String,
        label: j['label'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        targetDate: DateTime.parse(j['target_date'] as String),
        status: j['status'] as String,
        source: j['source'] as String,
      );
}

class PlannedTasksApi {
  PlannedTasksApi(this._ref);
  final Ref _ref;

  Future<List<PlannedTask>> fetch({
    required String tenantId,
    String? enterpriseId,
  }) async {
    final dio = _ref.read(dioProvider);
    final resp = await dio.get(
      '/api/planned-tasks',
      queryParameters: {
        if (enterpriseId != null) 'enterprise': enterpriseId,
      },
      options: Options(headers: {'X-Tenant-Id': tenantId}),
    );
    final data = resp.data as Map<String, dynamic>;
    return [
      for (final row in (data['tasks'] as List).cast<Map<String, dynamic>>())
        PlannedTask.fromJson(row),
    ];
  }
}

final plannedTasksApiProvider = Provider<PlannedTasksApi>((ref) {
  return PlannedTasksApi(ref);
});

final plannedTasksProvider = FutureProvider<List<PlannedTask>>((ref) async {
  final farms = await ref.watch(myFarmsProvider.future);
  if (farms.isEmpty) return const [];
  return ref.read(plannedTasksApiProvider).fetch(tenantId: farms.first.id);
});

/// Per-enterprise variant used by the Plan tab's Calendar view.
final plannedTasksForEnterpriseProvider =
    FutureProvider.family<List<PlannedTask>, String>((ref, enterpriseId) async {
  final farms = await ref.watch(myFarmsProvider.future);
  if (farms.isEmpty) return const [];
  return ref
      .read(plannedTasksApiProvider)
      .fetch(tenantId: farms.first.id, enterpriseId: enterpriseId);
});
