import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/primary_button.dart';
import 'record_state.dart';

/// Step 4 of 4 — matches /screens_download/mobile_record/_ Saved.png.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enterpriseName = ref.watch(recordControllerProvider).enterpriseName;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: GitakoSpacing.sm),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: GitakoColors.surface,
                      shape: const CircleBorder(side: BorderSide(color: GitakoColors.border)),
                      minimumSize: const Size(36, 36),
                    ),
                    onPressed: () {
                      ref.read(recordControllerProvider.notifier).reset();
                      context.go('/home');
                    },
                  ),
                  const SizedBox(width: GitakoSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('RECORD · STEP 4/4',
                            style: TextStyle(
                              color: GitakoColors.textSecondary,
                              fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                            )),
                        Text('Saved', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (enterpriseName.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: GitakoColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Text(enterpriseName,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.xxl),
              Center(
                child: Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(
                    color: GitakoColors.brandSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.eco, color: GitakoColors.brandDeep, size: 44),
                ),
              ),
              const SizedBox(height: GitakoSpacing.lg),
              const Center(
                child: Text('Saved on this phone',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Your manager will see this within minutes when the phone reconnects.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
                ),
              ),
              const SizedBox(height: GitakoSpacing.xl),
              const _SmartSuggestions(),
              const Spacer(),
              PrimaryButton(
                label: 'Done',
                leadingChevron: false,
                onPressed: () {
                  ref.read(recordControllerProvider.notifier).reset();
                  context.go('/home');
                },
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () {
                    final keptEnterprise = ref.read(recordControllerProvider);
                    ref.read(recordControllerProvider.notifier).reset();
                    ref.read(recordControllerProvider.notifier).setEnterprise(
                          id: keptEnterprise.enterpriseId ?? '',
                          name: keptEnterprise.enterpriseName,
                          kind: keptEnterprise.enterpriseKind,
                        );
                    context.go('/record/pick');
                  },
                  child: const Text('Record another',
                      style: TextStyle(color: GitakoColors.textPrimary, fontWeight: FontWeight.w600)),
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

class _SmartSuggestions extends StatelessWidget {
  const _SmartSuggestions();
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
          Text('SMART SUGGESTIONS',
              style: TextStyle(
                color: GitakoColors.textSecondary,
                fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
              )),
          SizedBox(height: GitakoSpacing.md),
          _Suggestion(
            icon: Icons.event_outlined,
            title: 'Schedule next check',
            sub: 'Activities like this work best with weekly check-ins.',
          ),
          SizedBox(height: GitakoSpacing.sm),
          _Suggestion(
            icon: Icons.inventory_2_outlined,
            title: 'Watch your inventory',
            sub: 'Stock will drop. Plan a reorder if needed.',
          ),
        ],
      ),
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title;
  final String sub;
  @override
  Widget build(BuildContext context) {
    return Row(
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
        const Icon(Icons.chevron_right, color: GitakoColors.textSecondary),
      ],
    );
  }
}
