import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/api_client.dart';

/// Splash matching /screens_download/onboarding_splash_done/_ Splash.png.
///
/// On launch we read the JWT from secure storage in parallel with the brand
/// dwell. If the user is already signed in, skip onboarding and go straight
/// to home. If their token later turns out to be invalid (401), the api
/// interceptor will clear it and the next launch will fall back to login.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final storage = ref.read(secureStorageProvider);
    final results = await Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 1200)),
      storage.read(key: 'access_token'),
    ]);
    if (!mounted) return;
    final token = results[1] as String?;
    if (token != null && token.isNotEmpty) {
      context.go('/home');
    } else {
      context.go('/onboarding/language');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [GitakoColors.background, GitakoColors.brandSoft],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 200, height: 60,
                        decoration: BoxDecoration(
                          color: GitakoColors.brandSoft,
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      const Text(
                        'Gítako',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w700,
                          color: GitakoColors.brand,
                          letterSpacing: -1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: GitakoSpacing.xl),
                  const Text(
                    'The farm OS for African farms',
                    style: TextStyle(fontSize: 14, color: GitakoColors.textSecondary),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0, right: 0, bottom: 32,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 6, height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 1
                              ? GitakoColors.brandDeep
                              : GitakoColors.textSecondary.withValues(alpha: 0.4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'V1.0 · 2026',
                    style: TextStyle(fontSize: 11, color: GitakoColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
