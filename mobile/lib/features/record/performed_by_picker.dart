import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/repositories/staff_repository.dart';
import '../auth/active_tenant.dart';
import '../auth/auth_state.dart';
import 'record_state.dart';

/// "Who did it?" row on the Speak screen. Defaults to the current user, but
/// owners + managers commonly record on behalf of field-staff — tapping the
/// row opens a bottom sheet of every member of the active farm.
class PerformedByPicker extends ConsumerWidget {
  const PerformedByPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recordControllerProvider);
    final farm = ref.watch(activeFarmProvider).asData?.value;
    final auth = ref.watch(authControllerProvider);

    if (farm == null) return const SizedBox.shrink();

    final displayName = state.performedByLabel.isNotEmpty
        ? state.performedByLabel
        : 'Me';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: 10),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: InkWell(
        onTap: () => _openPicker(context, ref, farm.id, auth.userId),
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFCDE0FF), shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                _initials(displayName),
                style: const TextStyle(
                  color: Color(0xFF3F6FB7), fontWeight: FontWeight.w700, fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: GitakoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('WHO DID IT?',
                      style: TextStyle(
                        color: GitakoColors.textSecondary,
                        fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                      )),
                  Text(displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ],
              ),
            ),
            const Icon(Icons.expand_more, color: GitakoColors.textSecondary),
          ],
        ),
      ),
    );
  }

  String _initials(String s) {
    if (s == 'Me') return 'ME';
    final parts = s.split(' ').where((p) => p.isNotEmpty).take(2);
    if (parts.isEmpty) return '?';
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  Future<void> _openPicker(
    BuildContext context, WidgetRef ref, String farmId, String? meUserId,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GitakoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PickerSheet(farmId: farmId, meUserId: meUserId),
    );
  }
}

class _PickerSheet extends ConsumerWidget {
  const _PickerSheet({required this.farmId, required this.meUserId});
  final String farmId;
  final String? meUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(farmStaffProvider(farmId));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GitakoSpacing.lg, GitakoSpacing.lg, GitakoSpacing.lg, GitakoSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Who did this work?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text(
              "Pick yourself if you did it. Pick a teammate if you're recording on their behalf.",
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: GitakoSpacing.md),
            // "Me" entry first so it's always a one-tap choice.
            _MemberRow(
              initials: 'ME',
              initialsBg: GitakoColors.brandSoft,
              initialsFg: GitakoColors.brandDeep,
              name: 'Me',
              role: 'You',
              onTap: () {
                ref.read(recordControllerProvider.notifier)
                    .setPerformedBy(userId: meUserId, label: 'Me');
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: GitakoSpacing.md),
            const Text('FARM TEAM',
                style: TextStyle(
                  color: GitakoColors.textSecondary,
                  fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                )),
            const SizedBox(height: 6),
            staffAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text("Couldn't load team: $e",
                    style: const TextStyle(color: GitakoColors.danger, fontSize: 12)),
              ),
              data: (staff) {
                if (staff.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('No teammates yet.',
                        style: TextStyle(color: GitakoColors.textSecondary)),
                  );
                }
                return Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: staff.length,
                    itemBuilder: (_, i) {
                      final s = staff[i];
                      return _MemberRow(
                        initials: s.initials,
                        initialsBg: const Color(0xFFCDE0FF),
                        initialsFg: const Color(0xFF3F6FB7),
                        name: s.label,
                        role: _humanRole(s.role),
                        onTap: () {
                          ref.read(recordControllerProvider.notifier)
                              .setPerformedBy(userId: s.userId, label: s.label);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _humanRole(String r) {
    switch (r) {
      case 'owner': return 'Owner';
      case 'manager': return 'Manager';
      case 'field_staff': return 'Field staff';
      case 'viewer': return 'Viewer';
    }
    return r;
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.initials,
    required this.initialsBg,
    required this.initialsFg,
    required this.name,
    required this.role,
    required this.onTap,
  });
  final String initials;
  final Color initialsBg;
  final Color initialsFg;
  final String name;
  final String role;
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
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: initialsBg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(initials,
                    style: TextStyle(
                      color: initialsFg, fontWeight: FontWeight.w700, fontSize: 12,
                    )),
              ),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(role,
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
