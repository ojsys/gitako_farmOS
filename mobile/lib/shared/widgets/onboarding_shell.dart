import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import 'gitako_wordmark.dart';

/// Standard chrome for an onboarding step: top bar with wordmark + step
/// progress, content slot, sticky bottom action.
class OnboardingShell extends StatelessWidget {
  const OnboardingShell({
    super.key,
    required this.step,
    required this.totalSteps,
    required this.pillLabel,
    required this.title,
    this.subtitle,
    required this.child,
    required this.primaryLabel,
    this.onPrimary,
    this.busy = false,
    this.showBack = true,
    this.leftAction,
    this.bottomCaption,
  });

  final int step;
  final int totalSteps;
  final String pillLabel;
  final String title;
  final String? subtitle;
  final Widget child;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool busy;
  final bool showBack;
  final Widget? leftAction;
  final String? bottomCaption;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: GitakoSpacing.sm),
              _StepBar(step: step, totalSteps: totalSteps),
              const SizedBox(height: GitakoSpacing.lg),
              if (showBack)
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        if (context.canPop()) context.pop();
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: GitakoColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: GitakoColors.border),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, size: 14),
                      ),
                    ),
                  ],
                ),
              if (showBack) const SizedBox(height: GitakoSpacing.md),
              _Pill(label: pillLabel),
              const SizedBox(height: GitakoSpacing.md),
              Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, height: 1.2)),
              if (subtitle != null) ...[
                const SizedBox(height: GitakoSpacing.sm),
                Text(subtitle!,
                    style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 14, height: 1.4)),
              ],
              const SizedBox(height: GitakoSpacing.lg),
              Expanded(child: child),
              Row(
                children: [
                  if (leftAction != null) Padding(
                    padding: const EdgeInsets.only(right: GitakoSpacing.md),
                    child: leftAction!,
                  ),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: (busy || onPrimary == null) ? null : onPrimary,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GitakoColors.brandDeep,
                          foregroundColor: GitakoColors.textOnDark,
                          disabledBackgroundColor: GitakoColors.brandDeep.withValues(alpha: 0.5),
                          disabledForegroundColor: GitakoColors.textOnDark,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: busy
                            ? const SizedBox(
                                width: 22, height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.chevron_right, size: 18),
                                  Text(primaryLabel,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              if (bottomCaption != null) ...[
                const SizedBox(height: 6),
                Center(
                  child: Text(bottomCaption!,
                      style: const TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
                ),
              ],
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.totalSteps});
  final int step;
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
              final active = i < step;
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
        Text('STEP $step OF $totalSteps',
            style: const TextStyle(
              color: GitakoColors.textSecondary,
              fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
            )),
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
      child: Text(label,
          style: const TextStyle(color: GitakoColors.brandDeep, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
