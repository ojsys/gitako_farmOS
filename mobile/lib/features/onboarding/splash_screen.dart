import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';

/// Minimal splash. The pixel-fidelity onboarding flow
/// (language → sign-up/log-in → phone → OTP → welcome carousel) lands in
/// deferred task #9, matching /screens_download/onboarding_splash_done/.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GitakoColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Gitako',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: GitakoColors.brand,
              ),
            ),
            const SizedBox(height: GitakoSpacing.sm),
            Text(
              'Farm OS',
              style: TextStyle(
                fontSize: 14,
                color: GitakoColors.textSecondary,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: GitakoSpacing.xxl),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: GitakoColors.brandDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
