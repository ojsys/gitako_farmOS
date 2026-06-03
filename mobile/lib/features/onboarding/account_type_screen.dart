import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/onboarding_shell.dart';
import 'onboarding_state.dart';

/// Step 2 of 6 — matches /screens_download/onboarding_farm_setup/_ Account type.png.
class AccountTypeScreen extends ConsumerWidget {
  const AccountTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingProvider).accountType ?? AccountType.ownFarm;

    return OnboardingShell(
      step: 2,
      totalSteps: 6,
      pillLabel: 'About you',
      title: 'How will you use Gitako?',
      subtitle:
          "We'll tune the home screen, defaults, and language to match. You can change this later.",
      primaryLabel: 'Continue',
      onPrimary: () => context.push('/onboarding/farm-name'),
      child: ListView(
        children: [
          for (final t in AccountType.values)
            Padding(
              padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
              child: _Card(
                selected: t == selected,
                icon: _iconFor(t),
                accent: _accentFor(t),
                title: t.title,
                subtitle: t.subtitle,
                onTap: () => ref.read(onboardingProvider.notifier).setAccountType(t),
              ),
            ),
        ],
      ),
    );
  }

  IconData _iconFor(AccountType t) {
    switch (t) {
      case AccountType.ownFarm:
        return Icons.eco;
      case AccountType.commercial:
        return Icons.layers;
      case AccountType.officer:
        return Icons.shield_outlined;
      case AccountType.coop:
        return Icons.group_outlined;
    }
  }

  Color _accentFor(AccountType t) {
    switch (t) {
      case AccountType.ownFarm:
        return GitakoColors.brandDeep;
      case AccountType.commercial:
        return const Color(0xFF205436);
      case AccountType.officer:
        return const Color(0xFF624A2F);
      case AccountType.coop:
        return const Color(0xFF6B47BC);
    }
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.selected,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? GitakoColors.brandSoft : GitakoColors.surface,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(
              color: selected ? GitakoColors.brandDeep : GitakoColors.border,
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    Text(subtitle, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? GitakoColors.brandDeep : GitakoColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
