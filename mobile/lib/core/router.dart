import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/onboarding/splash_screen.dart';

/// App router. Currently minimal: splash → home. The real flow (language pick,
/// OTP, welcome carousel, farm setup) lands in deferred task #9.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('No route: ${state.uri}')),
    ),
  );
});
