import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/onboarding/auth_choice_screen.dart';
import '../features/onboarding/language_screen.dart';
import '../features/onboarding/otp_screen.dart';
import '../features/onboarding/phone_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/sync/conflict_resolver_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/onboarding/language',
        builder: (_, __) => const LanguageScreen(),
      ),
      GoRoute(
        path: '/onboarding/auth-choice',
        builder: (_, __) => const AuthChoiceScreen(),
      ),
      GoRoute(
        path: '/onboarding/phone',
        builder: (_, __) => const PhoneScreen(),
      ),
      GoRoute(
        path: '/onboarding/otp',
        builder: (_, __) => const OtpScreen(),
      ),
      GoRoute(
        path: '/onboarding/welcome',
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/sync/conflicts',
        builder: (_, __) => const ConflictResolverScreen(),
      ),
    ],
  );
});
