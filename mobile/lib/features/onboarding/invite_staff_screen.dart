import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/onboarding_shell.dart';
import 'onboarding_state.dart';

/// Step 6 of 6 (also) — matches /screens_download/onboarding_farm_setup/_ Invite staff.png.
class InviteStaffScreen extends ConsumerWidget {
  const InviteStaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invites = ref.watch(onboardingProvider).invites;
    final count = invites.length;
    return OnboardingShell(
      step: 6,
      totalSteps: 6,
      pillLabel: 'Optional · do it later',
      title: 'Anyone else working on this farm?',
      subtitle:
          "Invite staff so they can record activities for you. You'll review and approve before they hit the books.",
      primaryLabel: count == 0 ? 'Continue' : 'Send invites · $count',
      onPrimary: () => context.push('/onboarding/all-set'),
      leftAction: TextButton(
        onPressed: () => context.push('/onboarding/all-set'),
        child: const Text('Skip for now',
            style: TextStyle(color: GitakoColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
      child: ListView(
        children: [
          const Text('YOUR TEAM',
              style: TextStyle(
                color: GitakoColors.textSecondary,
                fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: GitakoSpacing.sm),
          _MemberCard(
            initials: 'Y',
            initialsBg: GitakoColors.brandSoft,
            initialsFg: GitakoColors.brandDeep,
            title: 'You',
            subtitle: 'Owner · all access',
          ),
          for (final inv in invites)
            Padding(
              padding: const EdgeInsets.only(top: GitakoSpacing.sm),
              child: _MemberCard(
                initials: _initials(inv.name.isEmpty ? inv.phone : inv.name),
                initialsBg: const Color(0xFFCDE0FF),
                initialsFg: const Color(0xFF3F6FB7),
                title: inv.name.isEmpty ? inv.phone : inv.name,
                subtitle: inv.phone,
                roleLabel: _roleLabel(inv.role),
                onRemove: () => ref.read(onboardingProvider.notifier).removeInvite(inv),
              ),
            ),
          const SizedBox(height: GitakoSpacing.md),
          _AddInviteButton(),
          const SizedBox(height: GitakoSpacing.lg),
          const _RoleLegend(),
        ],
      ),
    );
  }

  static String _initials(String s) {
    final parts = s.split(' ').where((p) => p.isNotEmpty).take(2).toList();
    if (parts.isEmpty) return '?';
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  static String _roleLabel(String role) {
    switch (role) {
      case 'owner':
        return 'All access';
      case 'manager':
        return 'Records · Money';
      case 'field_staff':
        return 'Records';
      case 'viewer':
        return 'View only';
    }
    return role;
  }
}

class _AddInviteButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      onTap: () => _showInviteSheet(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: GitakoSpacing.md),
        decoration: BoxDecoration(
          color: GitakoColors.brandSoft,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          border: Border.all(
            color: GitakoColors.brandDeep,
            style: BorderStyle.solid,
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.add, color: GitakoColors.brandDeep),
              SizedBox(width: 6),
              Text('Invite by phone number',
                  style: TextStyle(color: GitakoColors.brandDeep, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

void _showInviteSheet(BuildContext context, WidgetRef ref) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: GitakoColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: _InviteSheet(ref: ref),
    ),
  );
}

class _InviteSheet extends StatefulWidget {
  const _InviteSheet({required this.ref});
  final WidgetRef ref;

  @override
  State<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<_InviteSheet> {
  final _phone = TextEditingController();
  final _name = TextEditingController();
  String _role = 'field_staff';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Invite a teammate', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: GitakoSpacing.lg),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
          ),
          const SizedBox(height: GitakoSpacing.md),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name (optional)'),
          ),
          const SizedBox(height: GitakoSpacing.md),
          DropdownButtonFormField<String>(
            value: _role,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Role'),
            items: const [
              DropdownMenuItem(
                value: 'manager',
                child: Text('Manager', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'field_staff',
                child: Text('Field staff', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'viewer',
                child: Text('View only', overflow: TextOverflow.ellipsis),
              ),
            ],
            onChanged: (v) => setState(() => _role = v ?? 'field_staff'),
          ),
          const SizedBox(height: 4),
          Text(
            _roleHint(_role),
            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: GitakoSpacing.lg),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _phone.text.trim().isEmpty
                  ? null
                  : () {
                      widget.ref.read(onboardingProvider.notifier).addInvite(
                            StaffInvite(
                              phone: _phone.text.trim(),
                              name: _name.text.trim(),
                              role: _role,
                            ),
                          );
                      Navigator.of(context).pop();
                    },
              child: const Text('Add to team'),
            ),
          ),
          const SizedBox(height: GitakoSpacing.md),
        ],
      ),
    );
  }

  String _roleHint(String role) {
    switch (role) {
      case 'manager':
        return 'Full access · approves records.';
      case 'field_staff':
        return 'Records activities · supervisor approves.';
      case 'viewer':
        return 'Read-only for family / advisors.';
    }
    return '';
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.initials,
    required this.initialsBg,
    required this.initialsFg,
    required this.title,
    required this.subtitle,
    this.roleLabel,
    this.onRemove,
  });

  final String initials;
  final Color initialsBg;
  final Color initialsFg;
  final String title;
  final String subtitle;
  final String? roleLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: initialsBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(initials,
                style: TextStyle(color: initialsFg, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          if (roleLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: GitakoColors.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(roleLabel!,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          if (onRemove != null)
            IconButton(
              icon: const Icon(Icons.more_horiz, color: GitakoColors.textSecondary),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

class _RoleLegend extends StatelessWidget {
  const _RoleLegend();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('HOW ROLES WORK',
              style: TextStyle(
                color: GitakoColors.textSecondary,
                fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
              )),
          SizedBox(height: GitakoSpacing.sm),
          _RoleRow(color: GitakoColors.brandDeep, label: 'Owner', desc: 'Everything — including money & team'),
          _RoleRow(color: Color(0xFF1F8B4C), label: 'Manager', desc: 'Full access · approves records'),
          _RoleRow(color: Color(0xFF8A8A8A), label: 'Field staff', desc: 'Records only · supervisor approves'),
          _RoleRow(color: Color(0xFFB6B6B6), label: 'View only', desc: 'Read-only · for family / advisors'),
        ],
      ),
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({required this.color, required this.label, required this.desc});
  final Color color;
  final String label;
  final String desc;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(desc,
                style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
