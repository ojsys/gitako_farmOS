import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/onboarding_shell.dart';
import 'onboarding_state.dart';

/// Step 6 of 6 (optional) — matches /screens_download/onboarding_farm_setup/_ KYC _ NIN.png.
/// NIN is opt-in. Skip lands on invite-staff (also step 6).
class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(onboardingProvider).ninDigits);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    final digits = _controller.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 11) return;
    ref.read(onboardingProvider.notifier).setNin(digits);
    context.push('/onboarding/invite-staff');
  }

  @override
  Widget build(BuildContext context) {
    final digits = _controller.text.replaceAll(RegExp(r'\D'), '');
    final isValid = digits.length == 11;
    return OnboardingShell(
      step: 6,
      totalSteps: 6,
      pillLabel: 'Optional · skip if you like',
      title: 'Want a loan or insurance later?',
      subtitle:
          'Adding your NIN now means partner banks and insurers can verify you instantly when you’re ready. We never share it without your consent.',
      primaryLabel: 'Verify NIN',
      onPrimary: isValid ? _verify : null,
      leftAction: TextButton(
        onPressed: () => context.push('/onboarding/invite-staff'),
        child: const Text('Skip for now',
            style: TextStyle(color: GitakoColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: GitakoColors.surface,
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              border: Border.all(color: GitakoColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: GitakoColors.brandSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.verified_user_outlined,
                      color: GitakoColors.brandDeep, size: 18),
                ),
                const SizedBox(width: GitakoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('NIN — 11 DIGITS',
                          style: TextStyle(
                            color: GitakoColors.textSecondary,
                            fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                          )),
                      TextField(
                        controller: _controller,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          hintText: '12345 67890 0',
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1ECFA),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.mic, size: 12, color: Color(0xFF6B47BC)),
                      SizedBox(width: 4),
                      Text('Speak it',
                          style: TextStyle(
                            color: Color(0xFF6B47BC),
                            fontSize: 11, fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: GitakoSpacing.lg),
          const Text('What this unlocks',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: GitakoSpacing.sm),
          const _Unlock(
            icon: Icons.account_balance_outlined,
            title: 'One-tap loan applications',
            sub: 'Banks see your verified ID + season record',
          ),
          const SizedBox(height: GitakoSpacing.sm),
          const _Unlock(
            icon: Icons.verified_user_outlined,
            title: 'Crop & livestock insurance',
            sub: 'Weather-index quotes from partners',
          ),
          const SizedBox(height: GitakoSpacing.sm),
          const _Unlock(
            icon: Icons.shopping_cart_outlined,
            title: 'Buy-now-pay-later inputs',
            sub: 'Selected agro-dealers offer credit',
          ),
          const SizedBox(height: GitakoSpacing.md),
          Container(
            padding: const EdgeInsets.all(GitakoSpacing.md),
            decoration: BoxDecoration(
              color: GitakoColors.surfaceMuted,
              borderRadius: BorderRadius.circular(GitakoRadius.md),
            ),
            child: Row(
              children: const [
                Icon(Icons.lock_outline, size: 16, color: GitakoColors.textSecondary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Stored encrypted. Shared only when you tap "share" on a specific partner request. Delete any time.',
                    style: TextStyle(fontSize: 12, color: GitakoColors.textSecondary),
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

class _Unlock extends StatelessWidget {
  const _Unlock({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title;
  final String sub;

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
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: GitakoColors.brandSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: GitakoColors.brandDeep, size: 18),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(sub, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
