import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/onboarding_shell.dart';
import 'onboarding_state.dart';

/// Step 5 of 6 — matches /screens_download/onboarding_farm_setup/_ Enterprises.png.
class EnterprisesScreen extends ConsumerWidget {
  const EnterprisesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingProvider).enterprises;
    final count = selected.length;
    final crops = EnterprisePick.values.where((e) => e.kind == 'crop').toList();
    final livestock = EnterprisePick.values.where((e) => e.kind != 'crop').toList();

    return OnboardingShell(
      step: 5,
      totalSteps: 6,
      pillLabel: 'What you grow',
      title: 'What do you produce?',
      subtitle:
          'Pick everything you do now — even small side projects. We turn each into an enterprise with its own loop.',
      primaryLabel: count == 0
          ? 'Pick at least one'
          : 'Continue with $count enterprise${count == 1 ? '' : 's'}',
      onPrimary: count == 0 ? null : () => context.push('/onboarding/kyc'),
      bottomCaption: count == 0 ? null : '$count selected · you can add more later',
      child: ListView(
        children: [
          const _SectionLabel('CROPS'),
          const SizedBox(height: GitakoSpacing.sm),
          _Grid(
            picks: crops,
            selected: selected,
            onToggle: (p) => ref.read(onboardingProvider.notifier).toggleEnterprise(p),
          ),
          const SizedBox(height: GitakoSpacing.lg),
          const _SectionLabel('LIVESTOCK & FISH'),
          const SizedBox(height: GitakoSpacing.sm),
          _Grid(
            picks: livestock,
            selected: selected,
            onToggle: (p) => ref.read(onboardingProvider.notifier).toggleEnterprise(p),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
          color: GitakoColors.textSecondary,
          fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600,
        ));
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.picks, required this.selected, required this.onToggle});
  final List<EnterprisePick> picks;
  final Set<EnterprisePick> selected;
  final ValueChanged<EnterprisePick> onToggle;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: picks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 110,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (_, i) {
        final p = picks[i];
        final isSelected = selected.contains(p);
        final iconColor = _accentFor(p);
        return Material(
          color: isSelected
              ? (p.kind == 'crop' ? GitakoColors.brandSoft : const Color(0xFFFBEFD7))
              : GitakoColors.surface,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          child: InkWell(
            onTap: () => onToggle(p),
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            child: Container(
              padding: const EdgeInsets.all(GitakoSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GitakoRadius.md),
                border: Border.all(
                  color: isSelected ? GitakoColors.brandDeep : GitakoColors.border,
                  width: isSelected ? 1.2 : 1,
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: iconColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(_iconFor(p), color: Colors.white, size: 18),
                      ),
                      const Spacer(),
                      Text(p.title,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text(p.subtitle,
                          style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                  if (isSelected)
                    const Positioned(
                      right: 0,
                      top: 0,
                      child: Icon(Icons.check_circle, color: GitakoColors.brandDeep, size: 18),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _iconFor(EnterprisePick p) {
    switch (p) {
      case EnterprisePick.broilers:
      case EnterprisePick.layers:
        return Icons.egg_outlined;
      case EnterprisePick.fish:
        return Icons.set_meal;
      case EnterprisePick.cattle:
      case EnterprisePick.goats:
      case EnterprisePick.sheep:
      case EnterprisePick.pigs:
        return Icons.pets;
      case EnterprisePick.processing:
        return Icons.factory_outlined;
      default:
        // All crops (maize, yam, sorghum, …) share the leaf icon.
        return Icons.grass;
    }
  }

  Color _accentFor(EnterprisePick p) {
    if (p.kind == 'crop') return GitakoColors.brandDeep;
    if (p.kind == 'fish') return const Color(0xFF7B6CD3);
    return const Color(0xFF624A2F);
  }
}
