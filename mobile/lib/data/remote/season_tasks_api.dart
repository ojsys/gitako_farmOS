import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import '../repositories/farm_repository.dart';

/// A persistent, assignable GAP task (M-season-tasks). Unlike PlannedTask
/// (read-only synth calendar), these are editable + completable.
class SeasonTask {
  SeasonTask({
    required this.id,
    required this.enterpriseId,
    required this.activityType,
    required this.label,
    required this.notes,
    required this.targetDate,
    required this.status,
    required this.source,
    required this.isOverdue,
    this.assignedTo,
    this.assignedToLabel,
  });

  final String id;
  final String enterpriseId;
  final String activityType;
  final String label;
  final String notes;
  final DateTime targetDate;
  final String status; // pending | done | skipped
  final String source;
  final bool isOverdue;
  final String? assignedTo;
  final String? assignedToLabel;

  factory SeasonTask.fromJson(Map<String, dynamic> j) => SeasonTask(
        id: j['id'] as String,
        enterpriseId: j['enterprise'] as String,
        activityType: j['activity_type'] as String? ?? '',
        label: j['label'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        targetDate: DateTime.parse(j['target_date'] as String),
        status: j['status'] as String? ?? 'pending',
        source: j['source'] as String? ?? '',
        isOverdue: j['is_overdue'] as bool? ?? false,
        assignedTo: j['assigned_to'] as String?,
        assignedToLabel: j['assigned_to_label'] as String?,
      );
}

class SeasonTasksApi {
  SeasonTasksApi(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);
  Options _h(String tenantId) => Options(headers: {'X-Tenant-Id': tenantId});

  Future<List<SeasonTask>> fetch({
    required String tenantId,
    String? enterpriseId,
    bool assignedToMe = false,
    String? status,
  }) async {
    final resp = await _dio.get('/api/season-tasks/', queryParameters: {
      if (enterpriseId != null) 'enterprise': enterpriseId,
      if (assignedToMe) 'assigned_to_me': 'true',
      if (status != null) 'status': status,
    }, options: _h(tenantId));
    final data = resp.data;
    final rows = (data is Map && data.containsKey('results')) ? data['results'] : data;
    return [
      for (final r in (rows as List).cast<Map<String, dynamic>>()) SeasonTask.fromJson(r),
    ];
  }

  Future<void> complete(String id, String tenantId) =>
      _dio.post('/api/season-tasks/$id/complete/', options: _h(tenantId));

  Future<void> skip(String id, String tenantId) =>
      _dio.post('/api/season-tasks/$id/skip/', options: _h(tenantId));

  Future<void> assign(String id, String tenantId, String? assigneeId) =>
      _dio.post('/api/season-tasks/$id/assign/',
          data: {'assignee': assigneeId}, options: _h(tenantId));

  Future<void> add({
    required String tenantId,
    required String enterpriseId,
    required String label,
    required String activityType,
    required DateTime targetDate,
    String notes = '',
  }) =>
      _dio.post('/api/season-tasks/add/', data: {
        'enterprise': enterpriseId,
        'label': label,
        'activity_type': activityType,
        'target_date': _ymd(targetDate),
        'notes': notes,
      }, options: _h(tenantId));

  Future<void> edit({
    required String id,
    required String tenantId,
    String? label,
    String? activityType,
    DateTime? targetDate,
    String? notes,
  }) =>
      _dio.patch('/api/season-tasks/$id/edit/', data: {
        if (label != null) 'label': label,
        if (activityType != null) 'activity_type': activityType,
        if (targetDate != null) 'target_date': _ymd(targetDate),
        if (notes != null) 'notes': notes,
      }, options: _h(tenantId));

  Future<void> remove(String id, String tenantId) =>
      _dio.delete('/api/season-tasks/$id/remove/', options: _h(tenantId));

  Future<void> regenerate(String enterpriseId, String tenantId) =>
      _dio.post('/api/season-tasks/generate/',
          data: {'enterprise': enterpriseId}, options: _h(tenantId));

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

final seasonTasksApiProvider = Provider<SeasonTasksApi>((ref) => SeasonTasksApi(ref));

/// Per-enterprise editable task list for the Plan Calendar tab.
final seasonTasksForEnterpriseProvider =
    FutureProvider.family<List<SeasonTask>, String>((ref, enterpriseId) async {
  final farms = await ref.watch(myFarmsProvider.future);
  if (farms.isEmpty) return const [];
  return ref.read(seasonTasksApiProvider).fetch(
        tenantId: farms.first.id,
        enterpriseId: enterpriseId,
      );
});

/// Farm-wide task list across ALL enterprises — used by the home screen's
/// "Today's Farm Work" so the farmer sees everything due today in one place,
/// regardless of which crop/flock/herd it belongs to.
final seasonTasksForFarmProvider = FutureProvider<List<SeasonTask>>((ref) async {
  final farms = await ref.watch(myFarmsProvider.future);
  if (farms.isEmpty) return const [];
  return ref.read(seasonTasksApiProvider).fetch(tenantId: farms.first.id);
});
