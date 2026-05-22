import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Six-box OTP input matching /screens_download/onboarding_splash_done/_ OTP.png.
/// The caller drives the value; this widget paints the boxes.
class OtpInputRow extends StatelessWidget {
  const OtpInputRow({super.key, required this.value, this.length = 6});

  final String value;
  final int length;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(length, (i) {
        final filled = i < value.length;
        final isCursor = i == value.length;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: GitakoColors.surface,
                  borderRadius: BorderRadius.circular(GitakoRadius.md),
                  border: Border.all(
                    color: isCursor
                        ? GitakoColors.brandDeep
                        : GitakoColors.border,
                    width: isCursor ? 1.6 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  filled ? value[i] : '',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: GitakoColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
