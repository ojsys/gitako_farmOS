import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/account_api.dart';
import '../../shared/widgets/gitako_wordmark.dart';
import '../../shared/widgets/primary_button.dart';
import 'onboarding_state.dart';

class _Lang {
  const _Lang(this.code, this.tag, this.name, this.sub);
  final String code;
  final String tag;
  final String name;
  final String sub;
}

const _languages = [
  _Lang('en', 'EN', 'English', 'English · Default'),
  _Lang('ha', 'HA', 'Hausa', 'Hausa · ≈50m speakers'),
  _Lang('yo', 'YO', 'Yorùbá', 'Yorùbá · ≈45m speakers'),
  _Lang('ig', 'IG', 'Igbo', 'Asụsụ Igbo · ≈30m speakers'),
  _Lang('pi', 'PC', 'Pidgin', 'Naija · Widely spoken'),
];

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key, this.isSettings = false});
  final bool isSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final me = ref.watch(meProvider).asData?.value;
    
    // If in settings, use me?.preferredLanguage as initial
    final currentLang = isSettings ? (me?.preferredLanguage ?? 'en') : state.language;

    return Scaffold(
      appBar: isSettings ? AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Change Language', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      ) : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isSettings) ...[
                const SizedBox(height: GitakoSpacing.sm),
                const _StepBar(currentStep: 1, totalSteps: 6),
                const SizedBox(height: GitakoSpacing.lg),
                const _Pill(label: 'Get started'),
              ],
              const SizedBox(height: GitakoSpacing.md),
              const Text(
                'Which language do you use?',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, height: 1.2),
              ),
              const SizedBox(height: GitakoSpacing.sm),
              const Text(
                'You can change this any time. Voice recognition works in all five.',
                style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: GitakoSpacing.lg),
              Expanded(
                child: ListView.separated(
                  itemCount: _languages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: GitakoSpacing.sm),
                  itemBuilder: (context, i) {
                    final lang = _languages[i];
                    final selected = currentLang == lang.code;
                    return _LangCard(
                      lang: lang,
                      selected: selected,
                      onTap: () async {
                        if (isSettings) {
                          await ref.read(accountApiProvider).updateMe(preferredLanguage: lang.code);
                          ref.invalidate(meProvider);
                          if (context.mounted) context.pop();
                        } else {
                          ref.read(onboardingProvider.notifier).setLanguage(lang.code);
                        }
                      },
                    );
                  },
                ),
              ),
              if (!isSettings) ...[
                const SizedBox(height: GitakoSpacing.md),
                PrimaryButton(
                  label: 'Continue',
                  onPressed: () => context.push('/onboarding/auth-choice'),
                ),
                const SizedBox(height: GitakoSpacing.md),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.currentStep, required this.totalSteps});
  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const GitakoWordmark(),
        const SizedBox(width: GitakoSpacing.md),
        Expanded(
          child: Row(
            children: List.generate(totalSteps, (i) {
              final active = i < currentStep;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: 3,
                  decoration: BoxDecoration(
                    color: active ? GitakoColors.brandDeep : GitakoColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: GitakoSpacing.md),
        Text(
          'STEP $currentStep OF $totalSteps',
          style: const TextStyle(
            color: GitakoColors.textSecondary,
            fontSize: 11,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: GitakoColors.brandSoft,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: GitakoColors.brandDeep,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LangCard extends StatelessWidget {
  const _LangCard({required this.lang, required this.selected, required this.onTap});

  final _Lang lang;
  final bool selected;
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
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: GitakoSpacing.md),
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
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: selected ? GitakoColors.brandDeep : GitakoColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  lang.tag,
                  style: TextStyle(
                    color: selected ? GitakoColors.textOnDark : GitakoColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lang.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    Text(lang.sub, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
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
