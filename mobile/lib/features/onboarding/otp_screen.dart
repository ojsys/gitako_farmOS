import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/auth_api.dart';
import '../../shared/widgets/numeric_keypad.dart';
import '../../shared/widgets/otp_input_row.dart';
import '../../shared/widgets/primary_button.dart';
import '../auth/auth_state.dart';
import 'onboarding_state.dart';

/// Matches /screens_download/onboarding_splash_done/_ OTP.png.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  String _code = '';
  bool _busy = false;
  String? _error;

  Duration _remaining = const Duration(seconds: 60);
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _ticker?.cancel();
    _remaining = const Duration(seconds: 60);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining.inSeconds <= 0) {
        _ticker?.cancel();
        return;
      }
      setState(() => _remaining = _remaining - const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _pushDigit(String d) {
    if (_code.length >= 6) return;
    setState(() => _code = '$_code$d');
    if (_code.length == 6) _submit();
  }

  void _popDigit() {
    if (_code.isEmpty) return;
    setState(() => _code = _code.substring(0, _code.length - 1));
  }

  Future<void> _submit() async {
    final phone = ref.read(onboardingProvider).phone;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(authApiProvider).verifyOtp(phone, _code);
      await ref.read(authControllerProvider.notifier).saveTokens(
        access: result.access,
        refresh: result.refresh,
        userId: result.userId,
      );
      if (!mounted) return;
      if (result.isNewUser) {
        context.go('/onboarding/welcome');
      } else {
        context.go('/home');
      }
    } on DioException catch (e) {
      setState(() {
        _error = _readError(e) ?? 'Invalid or expired code.';
        _code = '';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final phone = ref.read(onboardingProvider).phone;
    try {
      await ref.read(authApiProvider).requestOtp(phone);
      _startTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New code sent')),
        );
      }
    } on DioException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't resend code")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(onboardingProvider).phone;
    final mode = ref.watch(onboardingProvider).authMode;
    final isSignup = mode == AuthMode.signup;
    final canResend = _remaining.inSeconds <= 0;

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
                        isSignup ? 'SIGN UP · STEP 2 OF 2' : 'LOG IN · STEP 2 OF 2',
                        style: const TextStyle(
                          color: GitakoColors.textSecondary,
                          fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Text('Verify your phone',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.xl),
              const Text(
                'Enter the 6-digit code.',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, height: 1.2),
              ),
              const SizedBox(height: GitakoSpacing.sm),
              RichText(
                text: TextSpan(
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
                  children: [
                    const TextSpan(text: 'We just sent it to '),
                    TextSpan(
                      text: phone,
                      style: const TextStyle(color: GitakoColors.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    const TextSpan(text: '. '),
                    TextSpan(
                      text: 'Change number',
                      style: const TextStyle(color: GitakoColors.brandDeep, fontWeight: FontWeight.w600),
                      recognizer: null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: GitakoSpacing.lg),
              OtpInputRow(value: _code),
              const SizedBox(height: GitakoSpacing.md),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
                  child: Text(_error!, style: const TextStyle(color: GitakoColors.danger, fontSize: 13)),
                ),
              Container(
                padding: const EdgeInsets.all(GitakoSpacing.md),
                decoration: BoxDecoration(
                  color: GitakoColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(GitakoRadius.md),
                ),
                child: const Text(
                  'FROM SMS · GITAKO\nYour Gitako code is XXXXXX. Do not share with anyone. It expires in 10 minutes.',
                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12, height: 1.4),
                ),
              ),
              const SizedBox(height: GitakoSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Didn't get it?",
                    style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
                  ),
                  if (canResend)
                    TextButton(onPressed: _resend, child: const Text('Resend'))
                  else
                    Text(
                      'Resend in 0:${_remaining.inSeconds.toString().padLeft(2, '0')}',
                      style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
                    ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.sm),
              Row(
                children: const [
                  Icon(Icons.chat_bubble_outline, color: GitakoColors.brandDeep, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Get code on WhatsApp instead',
                    style: TextStyle(color: GitakoColors.brandDeep, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.lg),
              NumericKeypad(onDigit: _pushDigit, onBackspace: _popDigit),
              const Spacer(),
              PrimaryButton(
                label: 'Verify · ${_code.length}/6',
                onPressed: _code.length == 6 ? _submit : null,
                busy: _busy,
              ),
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

String? _readError(DioException e) {
  final body = e.response?.data;
  if (body is Map && body['detail'] is String) return body['detail'] as String;
  return null;
}
