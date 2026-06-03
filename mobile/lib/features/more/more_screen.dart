import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/account_api.dart';
import '../../data/remote/notifications_api.dart';
import '../../data/sync/sync_engine.dart';
import '../auth/active_tenant.dart';
import '../auth/sign_out_controller.dart';

/// "More" tab — modeled on /screens_download/mobile_home/More menu.png.
/// User profile header, navigation tiles for modules (most are stubs in v1),
/// utility rows, and a Sign out action at the bottom.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    final me = ref.watch(meProvider).asData?.value;
    final pending = ref.watch(syncPendingCountProvider).asData?.value ?? 0;
    final unread = ref.watch(unreadCountProvider).asData?.value ?? 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('More', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, GitakoSpacing.xl),
        children: [
          _Profile(
            name: me?.displayName ?? farm?.name ?? '—',
            farmName: farm?.name ?? '',
            region: farm?.region ?? '',
            language: me?.preferredLanguage,
          ),
          const SizedBox(height: GitakoSpacing.md),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.4,
            children: [
              _Tile(
                icon: Icons.layers_outlined,
                title: 'Enterprises',
                sub: 'Crops, flocks, herds',
                onTap: () => context.push('/enterprises'),
              ),
              _Tile(
                icon: Icons.pets_outlined,
                title: 'Livestock',
                sub: 'Flocks · herds · ponds',
                onTap: () => context.push('/livestock'),
              ),
              _Tile(
                icon: Icons.map_outlined,
                title: 'Block design',
                sub: 'Farm geometry · obstacles',
                onTap: () => context.push('/farm/blocks'),
              ),
              _Tile(
                icon: Icons.warehouse_outlined,
                title: 'Stores',
                sub: 'Inputs · feed · supplies',
                onTap: () => context.push('/inventory'),
              ),
              _Tile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                sub: unread == 0 ? 'All read' : '$unread unread',
                onTap: () => context.push('/notifications'),
              ),
              _Tile(
                icon: Icons.sync_outlined,
                title: 'Sync',
                sub: pending == 0 ? 'All saved' : '$pending pending',
                onTap: () => context.push('/sync'),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          _ListRow(
            icon: Icons.star_outline,
            title: 'Extension officer / vet',
            sub: 'Vets, suppliers & buyers',
            onTap: () => context.push('/more/parties'),
          ),
          _ListRow(
            icon: Icons.language_outlined,
            title: 'Language',
            sub: me?.preferredLanguage ?? 'English',
            onTap: () => context.push('/settings/language'),
          ),
          _ListRow(
            icon: Icons.people_outline,
            title: 'My team',
            sub: 'Invite & manage staff',
            onTap: () => context.push('/more/staff'),
          ),
          _ListRow(
            icon: Icons.settings_outlined,
            title: 'Settings & privacy',
            sub: 'Profile · security · notifications',
            onTap: () => context.push('/settings'),
          ),
          const SizedBox(height: GitakoSpacing.lg),
          _SignOutTile(onTap: () => _confirmSignOut(context, ref)),
          const SizedBox(height: GitakoSpacing.md),
          Center(
            child: Text(
              'Gitako · v0.1.0',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final signOut = ref.read(signOutControllerProvider);
    final pending = await signOut.pendingCount();
    if (!context.mounted) return;

    final action = await showDialog<_SignOutAction>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out?'),
        content: Text(
          pending == 0
              ? 'This phone will be wiped of farm records so the next person to '
                  "sign in here starts fresh. Your data on the server is untouched."
              : '$pending pending record${pending == 1 ? '' : 's'} on this phone '
                  "hasn't synced yet. They'll be lost if you sign out without syncing.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_SignOutAction.cancel),
            child: const Text('Cancel'),
          ),
          if (pending > 0)
            TextButton(
              onPressed: () => Navigator.of(context).pop(_SignOutAction.skipSync),
              child: const Text('Sign out anyway'),
            ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(
              pending > 0 ? _SignOutAction.syncThenOut : _SignOutAction.skipSync,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: pending > 0 ? GitakoColors.brandDeep : GitakoColors.danger,
            ),
            child: Text(pending > 0 ? 'Sync then sign out' : 'Sign out'),
          ),
        ],
      ),
    );
    if (action == null || action == _SignOutAction.cancel) return;
    if (!context.mounted) return;

    // Optimistic spinner so the user sees something while wipe happens.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await signOut.signOut(pushFirst: action == _SignOutAction.syncThenOut);
    } finally {
      if (context.mounted) Navigator.of(context).pop(); // dismiss spinner
    }
    if (!context.mounted) return;
    context.go('/onboarding/auth-choice');
  }
}

enum _SignOutAction { cancel, syncThenOut, skipSync }

class _Profile extends StatelessWidget {
  const _Profile({
    required this.name,
    required this.farmName,
    required this.region,
    this.language,
  });
  final String name;
  final String farmName;
  final String region;
  final String? language;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.brandSoft,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: const BoxDecoration(
              color: Color(0xFF6F92BC),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(name),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(
                    [if (farmName.isNotEmpty) farmName, if (region.isNotEmpty) region]
                        .join(' · '),
                    style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: GitakoColors.surface,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.verified_outlined, size: 12, color: GitakoColors.brandDeep),
                          SizedBox(width: 4),
                          Text('Signed in',
                              style: TextStyle(
                                color: GitakoColors.brandDeep,
                                fontSize: 11, fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: GitakoColors.surface,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Text(_languageLabel(language),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String s) {
    final parts = s.split(' ').where((p) => p.isNotEmpty).take(2).toList();
    if (parts.isEmpty) return '?';
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  static String _languageLabel(String? code) {
    const names = {
      'en': 'English', 'ha': 'Hausa', 'yo': 'Yorùbá', 'ig': 'Igbo', 'pcm': 'Pidgin',
    };
    return names[code] ?? 'English';
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.sub, required this.onTap});
  final IconData icon;
  final String title;
  final String sub;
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
          padding: const EdgeInsets.all(GitakoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: GitakoColors.brandSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: GitakoColors.brandDeep),
              ),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              Text(sub, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.icon, required this.title, required this.sub, required this.onTap});
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              border: Border.all(color: GitakoColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: GitakoColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: GitakoColors.textPrimary),
                ),
                const SizedBox(width: GitakoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text(sub,
                          style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: GitakoColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignOutTile extends StatelessWidget {
  const _SignOutTile({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFBE9E7),
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.danger.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.logout, color: GitakoColors.danger, size: 18),
              ),
              const SizedBox(width: GitakoSpacing.md),
              const Expanded(
                child: Text('Sign out',
                    style: TextStyle(fontWeight: FontWeight.w700, color: GitakoColors.danger)),
              ),
              const Icon(Icons.chevron_right, color: GitakoColors.danger),
            ],
          ),
        ),
      ),
    );
  }
}
