import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/repositories/staff_repository.dart';
import '../auth/active_tenant.dart';

/// Roles a teammate can be assigned — must match the backend
/// StaffMembership.ROLE_* choices. 'owner' is the farm creator and isn't
/// assignable/removable here.
const _assignableRoles = <(String, String)>[
  ('manager', 'Manager — full access'),
  ('field_staff', 'Field staff — record activities'),
  ('viewer', 'Viewer — read-only'),
];

List<DropdownMenuItem<String>> _roleMenuItems() => [
      for (final (value, label) in _assignableRoles)
        DropdownMenuItem(value: value, child: Text(label)),
    ];

String _roleLabel(String role) => switch (role) {
      'owner' => 'Owner',
      'manager' => 'Manager',
      'field_staff' => 'Field staff',
      'viewer' => 'Viewer',
      _ => role,
    };

class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    if (farm == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final staffAsync = ref.watch(farmStaffProvider(farm.id));

    return Scaffold(
      backgroundColor: GitakoColors.background,
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('My Team', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          IconButton(
            onPressed: () => _inviteStaff(context, ref, farm.id),
            icon: const Icon(Icons.person_add_outlined, color: GitakoColors.brandDeep),
          ),
        ],
      ),
      body: staffAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (members) {
          if (members.isEmpty) {
            return _EmptyState(onAdd: () => _inviteStaff(context, ref, farm.id));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(GitakoSpacing.lg),
            itemCount: members.length,
            separatorBuilder: (_, __) => const SizedBox(height: GitakoSpacing.md),
            itemBuilder: (ctx, i) => _StaffCard(
              member: members[i],
              onEdit: () => _editRole(context, ref, farm.id, members[i]),
              onDelete: () => _confirmRemove(context, ref, farm.id, members[i]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _inviteStaff(BuildContext context, WidgetRef ref, String farmId) async {
    final phoneController = TextEditingController();
    final nameController = TextEditingController();
    String role = 'field_staff';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Invite Team Member'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number', hintText: 'e.g. +234...'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: role,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: _roleMenuItems(),
                  onChanged: (v) => setState(() => role = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Invite'),
            ),
          ],
        ),
      ),
    );

    if (result == true && phoneController.text.trim().isNotEmpty) {
      try {
        await ref.read(staffRepositoryProvider).invite(
              farmId: farmId,
              phone: phoneController.text.trim(),
              role: role,
              fullName: nameController.text.trim(),
            );
        ref.invalidate(farmStaffProvider(farmId));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Team member invited')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Couldn’t invite: $e')),
          );
        }
      }
    }
  }

  Future<void> _editRole(BuildContext context, WidgetRef ref, String farmId, StaffMember member) async {
    if (member.role == 'owner') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("The farm owner's role can't be changed.")),
      );
      return;
    }
    // Guard against legacy/unknown roles so the dropdown always has a match.
    String role = _assignableRoles.any((r) => r.$1 == member.role) ? member.role : 'field_staff';
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Edit role · ${member.name}'),
          content: DropdownButtonFormField<String>(
            value: role,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Role'),
            items: _roleMenuItems(),
            onChanged: (v) => setState(() => role = v!),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (result == true && role != member.role) {
      try {
        await ref.read(staffRepositoryProvider).updateRole(farmId, member.membershipId, role);
        ref.invalidate(farmStaffProvider(farmId));
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Couldn’t update role: $e')),
          );
        }
      }
    }
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref, String farmId, StaffMember member) async {
    if (member.role == 'owner') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("The farm owner can't be removed.")),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from Team?'),
        content: Text('Are you sure you want to remove ${member.name} from your farm team?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: GitakoColors.danger),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(staffRepositoryProvider).remove(farmId, member.membershipId);
        ref.invalidate(farmStaffProvider(farmId));
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Couldn’t remove: $e')),
          );
        }
      }
    }
  }
}

class _StaffCard extends StatelessWidget {
  const _StaffCard({required this.member, required this.onEdit, required this.onDelete});
  final StaffMember member;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: GitakoColors.brandDeep.withValues(alpha: 0.1),
            child: Text(member.initials, style: const TextStyle(color: GitakoColors.brandDeep, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text('${_roleLabel(member.role)}${member.phone.isNotEmpty ? " · ${member.phone}" : ""}',
                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 20)),
          IconButton(onPressed: onDelete, icon: const Icon(Icons.person_remove_outlined, size: 20, color: GitakoColors.danger)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 64, color: GitakoColors.textSecondary),
            const SizedBox(height: GitakoSpacing.md),
            const Text('Your team is empty', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: GitakoSpacing.sm),
            const Text(
              'Invite staff and supervisors to help manage your farm activities.',
              textAlign: TextAlign.center,
              style: TextStyle(color: GitakoColors.textSecondary),
            ),
            const SizedBox(height: GitakoSpacing.xl),
            ElevatedButton(onPressed: onAdd, child: const Text('Invite First Member')),
          ],
        ),
      ),
    );
  }
}
