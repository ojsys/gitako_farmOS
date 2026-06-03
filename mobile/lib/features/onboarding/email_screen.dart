import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/remote/api_client.dart';
import '../../data/remote/auth_api.dart' as api_auth;
import '../../shared/widgets/primary_button.dart';
import 'onboarding_state.dart';

/// Email-channel entry screen — primary auth path per PRD update. Phone screen
/// is still available via "Use phone instead". Once a user has signed in
/// successfully we remember the email in secure storage for one-tap return.
class EmailScreen extends ConsumerStatefulWidget {
  const EmailScreen({super.key});

  @override
  ConsumerState<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends ConsumerState<EmailScreen> {
  late final TextEditingController _controller;
  bool _busy = false;
  String? _error;
  String? _quickEmail;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(onboardingProvider).email);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadQuickHint());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadQuickHint() async {
    final hint = await ref.read(secureStorageProvider).read(key: 'last_email');
    if (mounted && hint != null && hint.isNotEmpty) {
      setState(() => _quickEmail = hint);
    }
  }

  bool _isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
  }

  Future<void> _submit({String? override}) async {
    final email = (override ?? _controller.text).trim().toLowerCase();
    if (!_isValidEmail(email)) {
      setState(() => _error = 'Enter a valid email');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(api_auth.authApiProvider).requestOtp(
            recipient: email,
            channel: api_auth.AuthChannel.email,
          );
      ref.read(onboardingProvider.notifier).setEmail(email);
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
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: GitakoColors.surface,
                      shape: const CircleBorder(side: BorderSide(color: GitakoColors.border)),
                      minimumSize: const Size(36, 36),
                    ),
                    onPressed: () => context.pop(),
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
                      const Text('Your email',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.xl),
              Text(
                isSignup ? 'Sign in with email.' : 'Welcome back.',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, height: 1.2),
              ),
              const SizedBox(height: GitakoSpacing.sm),
              const Text(
                "We'll email you a 6-digit code. It's faster than SMS and free.",
                style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: GitakoSpacing.lg),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email_outlined, color: GitakoColors.textSecondary),
                  hintText: 'you@example.com',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(GitakoRadius.md),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(GitakoRadius.md),
                    borderSide: const BorderSide(color: GitakoColors.brandDeep, width: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _error ?? 'No password needed — we send a one-time code each time.',
                style: TextStyle(
                  fontSize: 12,
                  color: _error != null ? GitakoColors.danger : GitakoColors.textSecondary,
                ),
              ),
              if (!isSignup && _quickEmail != null) ...[
                const SizedBox(height: GitakoSpacing.md),
                _QuickEmailCard(
                  email: _quickEmail!,
                  busy: _busy,
                  onUse: () => _submit(override: _quickEmail),
                ),
              ],
              const Spacer(),
              PrimaryButton(label: 'Send code', onPressed: _submit, busy: _busy),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () {
                    ref.read(onboardingProvider.notifier).setAuthChannel(AuthChannel.phone);
                    context.pushReplacement('/onboarding/phone');
                  },
                  child: const Text(
                    'Use phone instead',
                    style: TextStyle(
                      color: GitakoColors.textPrimary, fontWeight: FontWeight.w600,
                    ),
                  ),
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

class _QuickEmailCard extends StatelessWidget {
  const _QuickEmailCard({required this.email, required this.busy, required this.onUse});
  final String email;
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
            decoration: const BoxDecoration(color: Color(0xFFCDE0FF), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              email.substring(0, 2).toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF3F6FB7), fontWeight: FontWeight.w700, fontSize: 12,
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
                Text(_maskEmail(email),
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

  String _maskEmail(String e) {
    final i = e.indexOf('@');
    if (i < 3) return e;
    return '${e.substring(0, 2)}***${e.substring(i)}';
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
      return 'Could not send code. Try again.';
  }
}
