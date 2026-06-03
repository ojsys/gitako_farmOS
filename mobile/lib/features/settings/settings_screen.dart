import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/account_api.dart';
import '../../data/remote/notifications_api.dart';

/// Languages Gitako targets (PRD: English + 4 Nigerian languages).
const _languages = <String, String>{
  'en': 'English',
  'ha': 'Hausa',
  'yo': 'Yorùbá',
  'ig': 'Igbo',
  'pcm': 'Nigerian Pidgin',
};

/// Settings & privacy — profile, language, daily digest. Wires /api/auth/me
/// and /api/notifications/digest-preference.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    return Scaffold(
      backgroundColor: GitakoColors.background,
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/more'),
        ),
        title: const Text('Settings & privacy',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
      ),
      body: me.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(error: e, onRetry: () => ref.invalidate(meProvider)),
        data: (profile) => _SettingsBody(profile: profile),
      ),
    );
  }
}

class _SettingsBody extends ConsumerStatefulWidget {
  const _SettingsBody({required this.profile});
  final MeDto profile;

  @override
  ConsumerState<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends ConsumerState<_SettingsBody> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late String _language;
  bool _savingProfile = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profile.fullName);
    _email = TextEditingController(text: widget.profile.email);
    _language = _languages.containsKey(widget.profile.preferredLanguage)
        ? widget.profile.preferredLanguage
        : 'en';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _savingProfile = true);
    try {
      await ref.read(accountApiProvider).updateMe(
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            preferredLanguage: _language,
          );
      ref.invalidate(meProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t save — check your connection')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, GitakoSpacing.sm,
          GitakoSpacing.lg, GitakoSpacing.xl),
      children: [
        const _SectionLabel('PROFILE'),
        _Field(label: 'Full name', controller: _name, hint: 'Your name'),
        _Field(label: 'Email', controller: _email, hint: 'you@example.com',
            keyboardType: TextInputType.emailAddress),
        _ReadOnlyField(label: 'Phone', value: widget.profile.phone),
        const SizedBox(height: GitakoSpacing.md),

        const _SectionLabel('LANGUAGE'),
        _Card(
          child: Column(
            children: [
              for (final entry in _languages.entries)
                RadioListTile<String>(
                  value: entry.key,
                  groupValue: _language,
                  onChanged: (v) => setState(() => _language = v!),
                  title: Text(entry.value),
                  activeColor: GitakoColors.brandDeep,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
            ],
          ),
        ),
        const SizedBox(height: GitakoSpacing.md),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _savingProfile ? null : _saveProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: GitakoColors.brandDeep,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _savingProfile
                ? const SizedBox(
                    height: 18, width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Save profile'),
          ),
        ),
        const SizedBox(height: GitakoSpacing.xl),

        const _SectionLabel('NOTIFICATIONS'),
        const _DigestSettings(),
      ],
    );
  }
}

/// Daily-digest enable + hour, backed by /digest-preference.
class _DigestSettings extends ConsumerWidget {
  const _DigestSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pref = ref.watch(digestPreferenceProvider);
    return pref.when(
      loading: () => const _Card(child: Padding(
        padding: EdgeInsets.all(GitakoSpacing.md),
        child: Center(child: SizedBox(height: 18, width: 18,
            child: CircularProgressIndicator(strokeWidth: 2))),
      )),
      error: (e, _) => _Card(child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Text('Couldn’t load notification settings.\n$e',
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
            ),
            TextButton(
              onPressed: () => ref.invalidate(digestPreferenceProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      )),
      data: (p) {
        final enabled = p['enabled'] as bool? ?? true;
        final hour = (p['send_hour'] as num?)?.toInt() ?? 18;
        return _Card(
          child: Column(
            children: [
              SwitchListTile(
                value: enabled,
                onChanged: (v) async {
                  await ref.read(notificationsApiProvider).setDigestPreference(enabled: v);
                  ref.invalidate(digestPreferenceProvider);
                },
                title: const Text('Daily summary'),
                subtitle: const Text('A once-a-day digest of your farm'),
                activeColor: GitakoColors.brandDeep,
                contentPadding: EdgeInsets.zero,
              ),
              if (enabled)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Send at'),
                  trailing: DropdownButton<int>(
                    value: hour,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (var h = 0; h < 24; h++)
                        DropdownMenuItem(value: h, child: Text(_hourLabel(h))),
                    ],
                    onChanged: (v) async {
                      if (v == null) return;
                      await ref.read(notificationsApiProvider).setDigestPreference(sendHour: v);
                      ref.invalidate(digestPreferenceProvider);
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _hourLabel(int h) {
    final period = h < 12 ? 'AM' : 'PM';
    final display = h % 12 == 0 ? 12 : h % 12;
    return '$display:00 $period';
  }
}

// ---------- small building blocks ----------

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: GitakoSpacing.sm, top: GitakoSpacing.sm),
        child: Text(text,
            style: const TextStyle(
              color: GitakoColors.textSecondary,
              fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600,
            )),
      );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md),
        decoration: BoxDecoration(
          color: GitakoColors.surface,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          border: Border.all(color: GitakoColors.border),
        ),
        child: child,
      );
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.controller, this.hint, this.keyboardType});
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            filled: true,
            fillColor: GitakoColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              borderSide: const BorderSide(color: GitakoColors.border),
            ),
          ),
        ),
      );
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: GitakoColors.surfaceMuted,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              borderSide: const BorderSide(color: GitakoColors.border),
            ),
          ),
          child: Text(value.isEmpty ? '—' : value),
        ),
      );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry, this.error});
  final VoidCallback onRetry;
  final Object? error;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(GitakoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Couldn’t load your settings.',
                  style: TextStyle(color: GitakoColors.textSecondary)),
              if (error != null) ...[
                const SizedBox(height: GitakoSpacing.sm),
                Text('$error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
              ],
              const SizedBox(height: GitakoSpacing.md),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      );
}
