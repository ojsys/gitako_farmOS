import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared state across the onboarding flow.
///
/// Survives navigations between language → auth chooser → phone → OTP →
/// welcome. Cleared when onboarding completes (router pushes /home).
enum AuthMode { signup, login }

class OnboardingState {
  const OnboardingState({
    this.language = 'en',
    this.authMode = AuthMode.signup,
    this.phone = '',
  });

  final String language;
  final AuthMode authMode;
  final String phone;

  OnboardingState copyWith({String? language, AuthMode? authMode, String? phone}) {
    return OnboardingState(
      language: language ?? this.language,
      authMode: authMode ?? this.authMode,
      phone: phone ?? this.phone,
    );
  }
}

class OnboardingController extends StateNotifier<OnboardingState> {
  OnboardingController() : super(const OnboardingState());

  void setLanguage(String code) => state = state.copyWith(language: code);
  void setAuthMode(AuthMode mode) => state = state.copyWith(authMode: mode);
  void setPhone(String phone) => state = state.copyWith(phone: phone);
}

final onboardingProvider =
    StateNotifierProvider<OnboardingController, OnboardingState>((ref) {
  return OnboardingController();
});
