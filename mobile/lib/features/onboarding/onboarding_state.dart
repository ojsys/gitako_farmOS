import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared state across the onboarding flow.
///
/// Holds answers from each step so we can commit them all at once at the end
/// (Farm + StaffMemberships + Enterprises). Survives navigation between
/// language → auth → phone → OTP → welcome → setup; cleared on home arrival.
enum AuthMode { signup, login }

/// Which channel the user is signing in / up with. Email is the default per
/// PRD update (cheaper, less network-dependent); phone stays as opt-in.
enum AuthChannel { email, phone }

enum AccountType {
  ownFarm('own', "I farm my own land", 'Crop, poultry, mixed — any size, including small'),
  commercial('commercial', 'I run a commercial farm', 'Multi-block, multi-flock. I have staff.'),
  officer('officer', "I'm a field officer or supervisor", 'I visit and record activities for many farmers.'),
  coop('coop', 'I run a cooperative or scheme', 'I manage a roster of farmers, push protocols.');

  const AccountType(this.code, this.title, this.subtitle);
  final String code;
  final String title;
  final String subtitle;
}

enum LandTenure { owned, leased, family, scheme }

enum EnterprisePick {
  maize('maize', 'Maize', 'Most common', 'crop'),
  cassava('cassava', 'Cassava', 'Long cycle', 'crop'),
  rice('rice', 'Rice', 'Wet season', 'crop'),
  yam('yam', 'Yam', '8-9 month cycle', 'crop'),
  sorghum('sorghum', 'Sorghum', 'Guinea corn', 'crop'),
  millet('millet', 'Millet', 'Short cycle', 'crop'),
  groundnut('groundnut', 'Groundnut', 'Legume', 'crop'),
  cowpea('cowpea', 'Cowpea', 'Beans', 'crop'),
  soybean('soybean', 'Soybean', 'Legume', 'crop'),
  tomato('tomato', 'Tomato', 'Vegetable', 'crop'),
  pepper('pepper', 'Pepper', 'Vegetable', 'crop'),
  vegetables('vegetables', 'Other veg', 'Leafy, okra…', 'crop'),
  broilers('broiler', 'Broilers', '8-week cycle', 'flock'),
  layers('layer', 'Layers', 'Eggs', 'flock'),
  fish('fish', 'Fish', 'Catfish, tilapia', 'fish'),
  cattle('cattle', 'Cattle', 'Beef, dairy', 'livestock'),
  goats('goat', 'Goats', 'Small ruminants', 'livestock'),
  sheep('sheep', 'Sheep', 'Small ruminants', 'livestock'),
  pigs('pig', 'Pigs', 'Piggery', 'livestock'),
  processing('cassava_garri', 'Processing', 'Garri, flour, meal', 'processing');

  const EnterprisePick(this.code, this.title, this.subtitle, this.kind);
  final String code;
  final String title;
  final String subtitle;
  final String kind;
}

class StaffInvite {
  const StaffInvite({required this.phone, required this.name, required this.role});
  final String phone;
  final String name;
  final String role;
}

class OnboardingState {
  const OnboardingState({
    this.language = 'en',
    this.authMode = AuthMode.signup,
    this.authChannel = AuthChannel.email,
    this.phone = '',
    this.email = '',
    this.accountType,
    this.farmName = '',
    this.landTenure = LandTenure.owned,
    this.lat,
    this.lng,
    this.boundary,
    this.region = '',
    this.addressText = '',
    this.enterprises = const <EnterprisePick>{},
    this.ninDigits = '',
    this.invites = const <StaffInvite>[],
  });

  final String language;
  final AuthMode authMode;
  final AuthChannel authChannel;
  final String phone;
  final String email;

  /// The currently-selected identifier — phone if channel is phone, else email.
  String get recipient => authChannel == AuthChannel.phone ? phone : email;

  final AccountType? accountType;
  final String farmName;
  final LandTenure landTenure;

  final double? lat;
  final double? lng;
  final String? boundary;
  final String region;
  final String addressText;

  final Set<EnterprisePick> enterprises;
  final String ninDigits;
  final List<StaffInvite> invites;

  OnboardingState copyWith({
    String? language,
    AuthMode? authMode,
    AuthChannel? authChannel,
    String? phone,
    String? email,
    AccountType? accountType,
    String? farmName,
    LandTenure? landTenure,
    double? lat,
    double? lng,
    String? boundary,
    String? region,
    String? addressText,
    Set<EnterprisePick>? enterprises,
    String? ninDigits,
    List<StaffInvite>? invites,
  }) {
    return OnboardingState(
      language: language ?? this.language,
      authMode: authMode ?? this.authMode,
      authChannel: authChannel ?? this.authChannel,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      accountType: accountType ?? this.accountType,
      farmName: farmName ?? this.farmName,
      landTenure: landTenure ?? this.landTenure,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      boundary: boundary ?? this.boundary,
      region: region ?? this.region,
      addressText: addressText ?? this.addressText,
      enterprises: enterprises ?? this.enterprises,
      ninDigits: ninDigits ?? this.ninDigits,
      invites: invites ?? this.invites,
    );
  }
}

class OnboardingController extends StateNotifier<OnboardingState> {
  OnboardingController() : super(const OnboardingState());

  void setLanguage(String code) => state = state.copyWith(language: code);
  void setAuthMode(AuthMode mode) => state = state.copyWith(authMode: mode);
  void setAuthChannel(AuthChannel ch) => state = state.copyWith(authChannel: ch);
  void setPhone(String phone) => state = state.copyWith(phone: phone, authChannel: AuthChannel.phone);
  void setEmail(String email) => state = state.copyWith(email: email, authChannel: AuthChannel.email);
  void setAccountType(AccountType t) => state = state.copyWith(accountType: t);
  void setFarmName(String name) => state = state.copyWith(farmName: name);
  void setLandTenure(LandTenure t) => state = state.copyWith(landTenure: t);
  void setLocation({double? lat, double? lng, String? boundary, String? region, String? address}) {
    state = state.copyWith(
      lat: lat, lng: lng, boundary: boundary, region: region, addressText: address,
    );
  }
  void toggleEnterprise(EnterprisePick p) {
    final next = {...state.enterprises};
    if (!next.add(p)) next.remove(p);
    state = state.copyWith(enterprises: next);
  }
  void setNin(String digits) => state = state.copyWith(ninDigits: digits);
  void addInvite(StaffInvite invite) =>
      state = state.copyWith(invites: [...state.invites, invite]);
  void removeInvite(StaffInvite invite) =>
      state = state.copyWith(invites: state.invites.where((i) => i != invite).toList());
}

final onboardingProvider =
    StateNotifierProvider<OnboardingController, OnboardingState>((ref) {
  return OnboardingController();
});
