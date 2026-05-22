import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// 3-column numeric keypad matching the on-screen pad in
/// /screens_download/onboarding_splash_done/_ Phone _sign up_.png.
///
/// The pad emits digits to `onDigit` and backspaces to `onBackspace`. The host
/// screen owns the value buffer — keep this widget stateless and reusable.
class NumericKeypad extends StatelessWidget {
  const NumericKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', 'backspace'],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.sm),
      decoration: BoxDecoration(
        color: GitakoColors.surfaceMuted,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in _rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  for (final key in row) _Key(label: key, onDigit: onDigit, onBackspace: onBackspace),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onDigit, required this.onBackspace});

  final String label;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) {
      return const Expanded(child: SizedBox(height: 60));
    }
    final isBackspace = label == 'backspace';
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: SizedBox(
          height: 60,
          child: Material(
            color: GitakoColors.surface,
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              onTap: () {
                if (isBackspace) {
                  onBackspace();
                } else {
                  onDigit(label);
                }
              },
              child: Center(
                child: isBackspace
                    ? const Icon(Icons.backspace_outlined,
                        size: 20, color: GitakoColors.textPrimary)
                    : Text(
                        label,
                        style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w500,
                          color: GitakoColors.textPrimary,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
