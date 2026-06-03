import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/gitako_wordmark.dart';
import 'onboarding_state.dart';

/// Matches /screens_download/onboarding_splash_done/_ Sign up _ log in.png.
class AuthChoiceScreen extends ConsumerWidget {
  const AuthChoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: GitakoSpacing.sm),
              const Center(child: GitakoWordmark(size: 20)),
              const SizedBox(height: GitakoSpacing.xxl),
              const Text(
                'One account. Every\nfarm you own or run.',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 1.2),
              ),
              const SizedBox(height: GitakoSpacing.md),
              const Text(
                'Phone-number first. No passwords to forget.',
                style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: GitakoSpacing.xl),
              _AuthCard(
                primary: true,
                icon: Icons.eco,
                title: "I'm new to Gitako",
                subtitle: 'Create an account with email',
                onTap: () {
                  ref.read(onboardingProvider.notifier).setAuthMode(AuthMode.signup);
                  ref.read(onboardingProvider.notifier).setAuthChannel(AuthChannel.email);
                  context.push('/onboarding/email');
                },
              ),
              const SizedBox(height: GitakoSpacing.sm),
              _AuthCard(
                primary: false,
                icon: Icons.person_outline,
                title: 'I already have an account',
                subtitle: 'Log in with email',
                onTap: () {
                  ref.read(onboardingProvider.notifier).setAuthMode(AuthMode.login);
                  ref.read(onboardingProvider.notifier).setAuthChannel(AuthChannel.email);
                  context.push('/onboarding/email');
                },
              ),
              const SizedBox(height: GitakoSpacing.sm),
              _AuthCard(
                primary: false,
                muted: true,
                icon: Icons.smartphone_outlined,
                title: 'Use phone instead',
                subtitle: 'SMS-based sign in (uses network credit)',
                onTap: () {
                  ref.read(onboardingProvider.notifier).setAuthMode(AuthMode.login);
                  ref.read(onboardingProvider.notifier).setAuthChannel(AuthChannel.phone);
                  context.push('/onboarding/phone');
                },
              ),
              const SizedBox(height: GitakoSpacing.sm),
              _AuthCard(
                primary: false,
                muted: true,
                icon: Icons.group_outlined,
                title: 'Joining a co-op?',
                subtitle: 'Use the invite code from your field officer',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Co-op invite flow coming soon')),
                ),
              ),
              const Spacer(),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.verified_user_outlined, size: 14, color: GitakoColors.textSecondary),
                    SizedBox(width: 4),
                    Text('Secured by OTP', style: TextStyle(fontSize: 12, color: GitakoColors.textSecondary)),
                    SizedBox(width: GitakoSpacing.md),
                    Icon(Icons.language, size: 14, color: GitakoColors.textSecondary),
                    SizedBox(width: 4),
                    Text('Nigeria', style: TextStyle(fontSize: 12, color: GitakoColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: GitakoSpacing.sm),
              const Center(
                child: Text(
                  "By continuing you agree to Gitako's terms and privacy notice.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: GitakoColors.textSecondary),
                ),
              ),
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
    this.muted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool primary;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final bg = primary
        ? GitakoColors.brandDeep
        : muted
            ? GitakoColors.surfaceMuted
            : GitakoColors.surface;
    final fg = primary ? GitakoColors.textOnDark : GitakoColors.textPrimary;
    final subFg = primary ? Colors.white70 : GitakoColors.textSecondary;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: GitakoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: primary ? null : Border.all(color: GitakoColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: primary ? Colors.white.withValues(alpha: 0.15) : GitakoColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: fg, size: 20),
              ),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 15)),
                    Text(subtitle, style: TextStyle(color: subFg, fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: fg.withValues(alpha: 0.6)),
            ],
          ),
        ),
      ),
    );
  }
}
