import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/sync/sync_engine.dart';
import '../../shared/widgets/primary_button.dart';
import '../auth/active_tenant.dart';
import '../auth/auth_state.dart';
import 'record_inputs.dart';
import 'record_state.dart';

/// Step 3 of 4 — matches /screens_download/mobile_record/_ Review _auto-filled_.png.
/// Confirms the auto-filled fields and writes the activity locally on submit.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _saving = false;

  Future<void> _submit() async {
    var state = ref.read(recordControllerProvider);
    final farm = ref.read(activeFarmProvider).asData?.value;
    final auth = ref.read(authControllerProvider);

    if (farm == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active farm. Set one up first.')),
      );
      return;
    }
    if (state.activityType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick an activity type to record.')),
      );
      context.go('/record/pick');
      return;
    }
    // If the user never explicitly picked an enterprise (multi-enterprise
    // case where the picker chip didn't auto-fire), grab the first one.
    if (state.enterpriseId == null) {
      final ents = await ref.read(
        enterprisesByFarmProvider(farm.id).future,
      );
      if (ents.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add at least one enterprise before recording.')),
        );
        return;
      }
      final first = ents.first;
      ref.read(recordControllerProvider.notifier).setEnterprise(
            id: first.id, name: first.name, kind: first.type,
          );
      state = ref.read(recordControllerProvider);
    }
    setState(() => _saving = true);
    try {
      final costKobo = state.costKobo ?? extractCostKobo(state.attrs) ?? 0;
      // Build inventory issues from any picks the user filled in. The qty
      // for each issue comes from the matching attrs entry — same field key.
      final issues = <ActivityInventoryIssue>[];
      for (final entry in state.inventoryPicks.entries) {
        final raw = state.attrs[entry.key];
        if (raw is num && raw > 0) {
          issues.add(ActivityInventoryIssue(
            itemId: entry.value.itemId,
            storeId: entry.value.storeId,
            qty: raw.toDouble(),
            notes: '${state.activityType?.label ?? "Activity"}: ${entry.key}',
          ));
        }
      }
      await ref.read(activityRepositoryProvider).createLocal(
            tenantId: farm.id,
            enterpriseId: state.enterpriseId!,
            type: state.activityType!.code,
            occurredAt: DateTime.now(),
            notes: state.transcript,
            costKobo: costKobo,
            lat: state.lat,
            lng: state.lng,
            photoKeys: state.photoPath != null ? [state.photoPath!] : const [],
            attrs: state.attrs,
            actorUserId: auth.userId,
            performedByUserId: state.performedByUserId,
            weather: state.weather ?? '',
            inventoryIssues: issues,
            taskId: state.taskId,
          );
      unawaited(ref.read(syncEngineProvider).requestSync());
      if (!mounted) return;
      context.go('/record/saved');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't save: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordControllerProvider);
    final type = state.activityType;
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: GitakoSpacing.sm),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: GitakoColors.surface,
                      shape: const CircleBorder(side: BorderSide(color: GitakoColors.border)),
                      minimumSize: const Size(36, 36),
                    ),
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: GitakoSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('RECORD · STEP 3/4',
                            style: TextStyle(
                              color: GitakoColors.textSecondary,
                              fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                            )),
                        Text('Check details',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (state.enterpriseName.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: GitakoColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Text(state.enterpriseName,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.md),
              Expanded(
                child: ListView(
                  children: [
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
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: GitakoColors.brandSoft,
                                  borderRadius: BorderRadius.circular(40),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check, color: GitakoColors.brandDeep, size: 12),
                                    SizedBox(width: 4),
                                    Text('Voice understood',
                                        style: TextStyle(color: GitakoColors.brandDeep, fontSize: 11, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('Tap any field to edit',
                                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
                            ],
                          ),
                          const Divider(height: GitakoSpacing.xl),
                          _DetailRow(
                            label: 'ACTIVITY',
                            value: type == null ? '—' : type.label,
                          ),
                          _DetailRow(
                            label: 'ENTERPRISE',
                            value: state.enterpriseName.isEmpty ? '—' : state.enterpriseName,
                          ),
                          if (state.taskId != null)
                            _DetailRow(
                              label: 'LINKED TASK',
                              value: state.taskLabel ?? '—',
                            ),
                          _DetailRow(
                            label: 'DATE · TIME',
                            value: DateFormat('EEE, MMM d · HH:mm').format(now),
                          ),
                          _DetailRow(
                            label: 'PERFORMED BY',
                            value: state.performedByLabel.isEmpty
                                ? 'Me'
                                : state.performedByLabel,
                          ),
                          if (state.weather != null)
                            _DetailRow(
                              label: 'WEATHER',
                              value: _weatherLabel(state.weather!),
                            ),
                          for (final f in inputsFor(type))
                            if (state.attrs[f.key] != null)
                              _DetailRow(
                                label: f.label.toUpperCase(),
                                value: _formatAttr(state.attrs[f.key], f),
                              ),
                          _DetailRow(
                            label: 'COST',
                            value: _displayCost(state),
                          ),
                          _DetailRow(
                            label: 'EVIDENCE',
                            value: state.photoPath != null
                                ? '1 photo${state.lat != null ? ' · GPS stamped' : ''}'
                                : 'No photo',
                          ),
                          _DetailRow(
                            label: 'NOTES',
                            value: state.transcript.isEmpty ? '—' : state.transcript,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: GitakoSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(GitakoSpacing.md),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F0F8),
                        borderRadius: BorderRadius.circular(GitakoRadius.md),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.verified_outlined, color: Color(0xFF1F6F8B)),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(fontSize: 13),
                                children: [
                                  TextSpan(
                                    text: 'Supervisor approval needed. ',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  TextSpan(
                                    text:
                                        'A manager will review this record before it counts in the ledger.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                label: 'Submit for approval',
                onPressed: _saving ? null : _submit,
                busy: _saving,
              ),
              const SizedBox(height: 4),
              const Center(
                child: Text('Saves on this phone first. Sync happens automatically.',
                    style: TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
              ),
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.isLast = false});
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : GitakoSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(label,
                style: const TextStyle(
                  color: GitakoColors.textSecondary,
                  fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                )),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

void unawaited(Future<void> _) {}

String _weatherLabel(String code) {
  switch (code) {
    case 'just_rained': return 'Just rained';
    case 'about_to_rain': return 'About to rain';
    case 'clear': return 'Clear · no rain expected';
  }
  return code;
}

String _formatAttr(dynamic value, InputField f) {
  if (value == null) return '—';
  if (f.kind == InputKind.money && value is num) {
    return '₦${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)}';
  }
  final s = value.toString();
  return f.unit != null && f.unit!.isNotEmpty ? '$s ${f.unit}' : s;
}

String _displayCost(state) {
  final fromState = state.costKobo;
  final derived = extractCostKobo(state.attrs);
  final kobo = (fromState ?? 0) > 0 ? fromState : derived;
  if (kobo == null || kobo == 0) return 'No cost recorded';
  return '₦${(kobo / 100).toStringAsFixed(0)}';
}
