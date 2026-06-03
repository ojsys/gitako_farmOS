import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/onboarding_shell.dart';
import 'onboarding_state.dart';

/// Step 3 of 6 — matches /screens_download/onboarding_farm_setup/_ Farm name _ type.png.
class FarmNameScreen extends ConsumerStatefulWidget {
  const FarmNameScreen({super.key});

  @override
  ConsumerState<FarmNameScreen> createState() => _FarmNameScreenState();
}

class _FarmNameScreenState extends ConsumerState<FarmNameScreen> {
  late final TextEditingController _controller;

  static const _suggestions = ["Musa's Farm", 'Kwoi Plot', 'Main Field', 'Block 1'];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(onboardingProvider).farmName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final tenure = state.landTenure;
    final canContinue = _controller.text.trim().isNotEmpty;

    return OnboardingShell(
      step: 3,
      totalSteps: 6,
      pillLabel: 'Your farm',
      title: 'What do you call this farm?',
      subtitle: "Pick something you'll recognize. You can add more farms later.",
      primaryLabel: 'Continue',
      onPrimary: canContinue
          ? () {
              ref.read(onboardingProvider.notifier).setFarmName(_controller.text.trim());
              context.push('/onboarding/farm-location');
            }
          : null,
      child: ListView(
        children: [
          _NameField(
            controller: _controller,
            onChanged: (v) {
              ref.read(onboardingProvider.notifier).setFarmName(v);
              setState(() {});
            },
          ),
          const SizedBox(height: GitakoSpacing.md),
          Text('Suggestions:',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
          const SizedBox(height: GitakoSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _suggestions)
                ActionChip(
                  label: Text(s),
                  backgroundColor: GitakoColors.surface,
                  shape: StadiumBorder(side: BorderSide(color: GitakoColors.border)),
                  onPressed: () {
                    _controller.text = s;
                    ref.read(onboardingProvider.notifier).setFarmName(s);
                    setState(() {});
                  },
                ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.lg),
          const Text('Who owns this land?',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: GitakoSpacing.sm),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 84,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            children: [
              _TenureCard(label: 'Owned', sub: 'I own the land', t: LandTenure.owned, current: tenure),
              _TenureCard(label: 'Leased', sub: 'Rented or shared', t: LandTenure.leased, current: tenure),
              _TenureCard(label: 'Family', sub: 'Inherited / collective', t: LandTenure.family, current: tenure),
              _TenureCard(label: 'Scheme', sub: 'Out-grower / contract', t: LandTenure.scheme, current: tenure),
            ],
          ),
          const SizedBox(height: GitakoSpacing.lg),
          const Text('Current season',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: GitakoSpacing.sm),
          Container(
            padding: const EdgeInsets.all(GitakoSpacing.md),
            decoration: BoxDecoration(
              color: GitakoColors.surface,
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              border: Border.all(color: GitakoColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('2026 · Wet Season',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text('Apr 2026 → Oct 2026 · auto-detected',
                          style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: GitakoColors.brandSoft,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.check, size: 12, color: GitakoColors.brandDeep),
                      SizedBox(width: 4),
                      Text('Locked',
                          style: TextStyle(color: GitakoColors.brandDeep, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.brandDeep, width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(Icons.layers_outlined, size: 18, color: GitakoColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "e.g. Musa's Farm",
              ),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          const VerticalDivider(width: 16, thickness: 1),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.mic, size: 14, color: GitakoColors.brandDeep),
              SizedBox(width: 4),
              Text('Voice',
                  style: TextStyle(color: GitakoColors.brandDeep, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TenureCard extends ConsumerWidget {
  const _TenureCard({required this.label, required this.sub, required this.t, required this.current});
  final String label;
  final String sub;
  final LandTenure t;
  final LandTenure current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = t == current;
    return Material(
      color: selected ? GitakoColors.brandSoft : GitakoColors.surface,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: () => ref.read(onboardingProvider.notifier).setLandTenure(t),
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Container(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(
              color: selected ? GitakoColors.brandDeep : GitakoColors.border,
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              Text(sub, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
