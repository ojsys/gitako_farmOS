import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/api_client.dart';
import '../../data/remote/auth_api.dart' as api_auth;
import '../../shared/widgets/numeric_keypad.dart';
import '../../shared/widgets/primary_button.dart';
import 'onboarding_state.dart';

/// Matches /screens_download/onboarding_splash_done/_ Phone _sign up_.png
/// and _ Phone _log in_.png. Single screen with mode-driven copy.
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  String _digits = '';
  final String _countryCode = '+234';
  bool _busy = false;
  String? _error;
  String? _quickPhone; // last-used phone, for the Quick log-in card

  static const _maxDigits = 10; // Nigerian local number length

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadQuickHint());
  }

  Future<void> _loadQuickHint() async {
    final hint = await ref.read(secureStorageProvider).read(key: 'last_phone');
    if (mounted && hint != null && hint.isNotEmpty) {
      setState(() => _quickPhone = hint);
    }
  }

  Future<void> _quickLogin() async {
    if (_quickPhone == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(api_auth.authApiProvider).requestOtp(
            recipient: _quickPhone!, channel: api_auth.AuthChannel.phone,
          );
      ref.read(onboardingProvider.notifier).setAuthMode(AuthMode.login);
      ref.read(onboardingProvider.notifier).setPhone(_quickPhone!);
      if (mounted) context.push('/onboarding/otp');
    } on DioException catch (e) {
      setState(() => _error = _explain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _pushDigit(String d) {
    if (_digits.length >= _maxDigits) return;
    setState(() => _digits = '$_digits$d');
  }

  void _popDigit() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  String get _formatted {
    if (_digits.isEmpty) return '';
    final parts = <String>[];
    if (_digits.length <= 3) {
      parts.add(_digits);
    } else if (_digits.length <= 6) {
      parts.add(_digits.substring(0, 3));
      parts.add(_digits.substring(3));
    } else {
      parts.add(_digits.substring(0, 3));
      parts.add(_digits.substring(3, 6));
      parts.add(_digits.substring(6));
    }
    return parts.join(' ');
  }

  String get _fullPhone => '$_countryCode${_digits.startsWith('0') ? _digits.substring(1) : _digits}';

  Future<void> _submit() async {
    if (_digits.length < 10) {
      setState(() => _error = 'Enter a 10-digit number');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(api_auth.authApiProvider).requestOtp(
            recipient: _fullPhone, channel: api_auth.AuthChannel.phone,
          );
      ref.read(onboardingProvider.notifier).setPhone(_fullPhone);
      if (mounted) context.push('/onboarding/otp');
    } on DioException catch (e) {
      setState(() => _error = _explain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(onboardingProvider).authMode;
    final isSignup = mode == AuthMode.signup;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: GitakoColors.surface,
                      shape: const CircleBorder(side: BorderSide(color: GitakoColors.border)),
                      minimumSize: const Size(36, 36),
                    ),
                  ),
                  const SizedBox(width: GitakoSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSignup ? 'SIGN UP · STEP 1 OF 2' : 'LOG IN · STEP 1 OF 2',
                        style: const TextStyle(
                          color: GitakoColors.textSecondary,
                          fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Text('Your phone number',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.xl),
              Text(
                isSignup ? "Let's start with your number." : 'Welcome back.',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, height: 1.2),
              ),
              const SizedBox(height: GitakoSpacing.sm),
              const Text(
                "We'll text you a 6-digit code. This becomes your Gitako ID.",
                style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: GitakoSpacing.lg),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: 4),
                decoration: BoxDecoration(
                  color: GitakoColors.surface,
                  borderRadius: BorderRadius.circular(GitakoRadius.md),
                  border: Border.all(color: GitakoColors.brandDeep, width: 1.4),
                ),
                child: Row(
                  children: [
                    const Text('🇳🇬', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: GitakoSpacing.sm),
                    Text(_countryCode,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 4),
                    const Icon(Icons.expand_more, size: 18),
                    const VerticalDivider(width: 24, thickness: 1),
                    Expanded(
                      child: Text(
                        _formatted.isEmpty ? '801 234 5678' : _formatted,
                        style: TextStyle(
                          fontSize: 18,
                          color: _formatted.isEmpty ? GitakoColors.textSecondary : GitakoColors.textPrimary,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: GitakoSpacing.sm),
              Row(
                children: [
                  const Icon(Icons.info_outline, size: 14, color: GitakoColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _error ?? 'Use the number that gets WhatsApp — codes can come there too.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _error != null ? GitakoColors.danger : GitakoColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (!isSignup && _quickPhone != null) ...[
                const SizedBox(height: GitakoSpacing.md),
                _QuickLoginCard(
                  phone: _quickPhone!,
                  busy: _busy,
                  onUse: _quickLogin,
                ),
              ],
              const SizedBox(height: GitakoSpacing.lg),
              NumericKeypad(onDigit: _pushDigit, onBackspace: _popDigit),
              const Spacer(),
              PrimaryButton(label: 'Send code', onPressed: _submit, busy: _busy),
              const SizedBox(height: 4),
              const Center(
                child: Text(
                  'Standard SMS rates may apply',
                  style: TextStyle(fontSize: 11, color: GitakoColors.textSecondary),
                ),
              ),
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

/// "QUICK LOG IN" card matching /screens_download/onboarding_splash_done/_ Phone _log in_.png.
/// Shown only in login mode, when a previous successful sign-in left a phone
/// hint behind. Tap to pre-fill + fire OTP.
class _QuickLoginCard extends StatelessWidget {
  const _QuickLoginCard({required this.phone, required this.busy, required this.onUse});
  final String phone;
  final bool busy;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: 10),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFCDE0FF),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(phone),
              style: const TextStyle(
                color: Color(0xFF3F6FB7),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('QUICK LOG IN',
                    style: TextStyle(
                      color: GitakoColors.textSecondary,
                      fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                    )),
                Text(_mask(phone),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          TextButton(
            onPressed: busy ? null : onUse,
            style: TextButton.styleFrom(
              backgroundColor: GitakoColors.brandSoft,
              foregroundColor: GitakoColors.brandDeep,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            ),
            child: busy
                ? const SizedBox(
                    width: 14, height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.6, color: GitakoColors.brandDeep,
                    ),
                  )
                : const Text('Use',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  /// Two-letter initials derived from the trailing digits, so an anonymous
  /// hint still feels personal-ish: "+2348061234567" → "67".
  String _initials(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 2) return '?';
    return digits.substring(digits.length - 2);
  }

  /// "+2348061234567" → "+234 806 *** 4567"
  String _mask(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6) return phone;
    final country = phone.startsWith('+') ? '+${digits.substring(0, digits.length - 10)}' : '';
    final local = digits.substring(digits.length - 10);
    final first = local.substring(0, 3);
    final last = local.substring(local.length - 4);
    return '$country $first *** $last'.trim();
  }
}

String _explain(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionError:
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return "Can't reach the server. Check your connection and the API URL.";
    case DioExceptionType.badResponse:
      final body = e.response?.data;
      if (body is Map && body['detail'] is String) return body['detail'] as String;
      return 'Server returned ${e.response?.statusCode}. Try again.';
    case DioExceptionType.cancel:
      return 'Request cancelled.';
    case DioExceptionType.badCertificate:
      return 'TLS certificate problem.';
    case DioExceptionType.unknown:
      return 'Could not send code. Try again.';
  }
}
