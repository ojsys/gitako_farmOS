import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/api_client.dart';
import '../../data/remote/auth_api.dart' as api_auth;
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
    final onb = ref.read(onboardingProvider);
    final recipient = onb.recipient;
    final channel = onb.authChannel == AuthChannel.phone
        ? api_auth.AuthChannel.phone
        : api_auth.AuthChannel.email;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(api_auth.authApiProvider)
          .verifyOtp(recipient: recipient, channel: channel, code: _code);
      await ref.read(authControllerProvider.notifier).saveTokens(
            access: result.access,
            refresh: result.refresh,
            userId: result.userId,
          );
      // Remember the recipient under the right key so the next launch's quick
      // sign-in card can pre-fill. Both keys survive sign-out (the wipe only
      // clears auth tokens, not these hints).
      final hintKey = channel == api_auth.AuthChannel.phone ? 'last_phone' : 'last_email';
      await ref.read(secureStorageProvider).write(key: hintKey, value: recipient);
      if (!mounted) return;
      if (result.isNewUser) {
        context.go('/onboarding/welcome');
      } else {
        context.go('/home');
      }
    } on DioException catch (e) {
      setState(() {
        _error = _explain(e);
        _code = '';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final onb = ref.read(onboardingProvider);
    final channel = onb.authChannel == AuthChannel.phone
        ? api_auth.AuthChannel.phone
        : api_auth.AuthChannel.email;
    try {
      await ref.read(api_auth.authApiProvider).requestOtp(
            recipient: onb.recipient, channel: channel,
          );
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
    final onb = ref.watch(onboardingProvider);
    final recipient = onb.recipient;
    final isEmail = onb.authChannel == AuthChannel.email;
    final isSignup = onb.authMode == AuthMode.signup;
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
                      Text(isEmail ? 'Verify your email' : 'Verify your phone',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
                      text: recipient,
                      style: const TextStyle(color: GitakoColors.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    const TextSpan(text: '. '),
                    TextSpan(
                      text: isEmail ? 'Change email' : 'Change number',
                      style: const TextStyle(color: GitakoColors.brandDeep, fontWeight: FontWeight.w600),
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
                child: Text(
                  isEmail
                      ? 'FROM EMAIL · GITAKO\nCheck your inbox (and spam folder). The code expires in 5 minutes.'
                      : 'FROM SMS · GITAKO\nYour Gitako code is XXXXXX. Do not share with anyone. It expires in 5 minutes.',
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12, height: 1.4),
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
              if (!isEmail) Row(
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

String _explain(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionError:
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return "Can't reach the server. Check your connection.";
    case DioExceptionType.badResponse:
      final body = e.response?.data;
      if (body is Map && body['detail'] is String) return body['detail'] as String;
      return 'Server returned ${e.response?.statusCode}. Try again.';
    case DioExceptionType.cancel:
      return 'Request cancelled.';
    case DioExceptionType.badCertificate:
      return 'TLS certificate problem.';
    case DioExceptionType.unknown:
      return 'Invalid or expired code.';
  }
}
