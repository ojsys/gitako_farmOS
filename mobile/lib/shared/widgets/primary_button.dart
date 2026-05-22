import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// The big dark-green pill button at the bottom of every onboarding screen.
/// Matches the "Continue" / "Send code" / "Verify" buttons in
/// /screens_download/onboarding_splash_done/.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingChevron = true,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool leadingChevron;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || busy;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: disabled ? null : onPressed,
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
                  if (leadingChevron)
                    const Icon(Icons.chevron_right, size: 18),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
      ),
    );
  }
}
