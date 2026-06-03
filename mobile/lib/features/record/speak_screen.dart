import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../core/theme.dart';
import '../../shared/widgets/primary_button.dart';
import 'activity_inputs_panel.dart';
import 'enterprise_picker.dart';
import 'performed_by_picker.dart';
import 'record_inputs.dart';
import 'record_state.dart';
import 'weather_picker.dart';

/// Step 2 of 4 — matches /screens_download/mobile_record/_ Speak _ photo.png.
class SpeakScreen extends ConsumerStatefulWidget {
  const SpeakScreen({super.key});

  @override
  ConsumerState<SpeakScreen> createState() => _SpeakScreenState();
}

class _SpeakScreenState extends ConsumerState<SpeakScreen> {
  final _speech = stt.SpeechToText();
  bool _speechReady = false;
  String? _speechError;
  bool _listening = false;
  bool _useText = false;
  double _level = 0;
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: ref.read(recordControllerProvider).transcript);
    _initSpeech();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    final ok = await _speech.initialize(
      onStatus: (s) {
        if (mounted) setState(() => _listening = s == 'listening');
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          _speechError = e.errorMsg;
        });
      },
    );
    if (mounted) {
      setState(() {
        _speechReady = ok;
        // On simulator / no entitlement, default to text mode so the screen
        // isn't a dead-end.
        if (!ok) {
          _useText = true;
        }
      });
    }
  }

  Future<void> _toggleListen() async {
    setState(() => _speechError = null);
    if (!_speechReady) {
      setState(() => _useText = true);
      return;
    }
    if (_listening) {
      await _speech.stop();
      return;
    }
    await _speech.listen(
      onResult: (r) {
        _textController.text = r.recognizedWords;
        ref.read(recordControllerProvider.notifier).setTranscript(
              r.recognizedWords,
              recognizedOk: r.finalResult,
            );
        if (mounted) setState(() {});
      },
      onSoundLevelChange: (l) {
        if (!mounted) return;
        // Normalize -2..10 dB range to 0..1.
        final clamped = ((l + 2) / 12).clamp(0.0, 1.0);
        setState(() => _level = clamped);
      },
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        pauseFor: const Duration(seconds: 3),
        listenFor: const Duration(seconds: 30),
      ),
    );
  }

  Future<void> _capturePhoto() async {
    final source = await _pickSource();
    if (source == null) return;
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1600,
      );
      if (xfile != null) {
        ref.read(recordControllerProvider.notifier).setPhoto(xfile.path);
        await _maybeTagGps();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't open ${source == ImageSource.camera ? 'camera' : 'gallery'}: $e")),
        );
      }
    }
  }

  Future<ImageSource?> _pickSource() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: GitakoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: GitakoColors.brandSoft, borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.camera_alt, color: GitakoColors.brandDeep),
              ),
              title: const Text('Take photo'),
              subtitle: const Text('One tap — GPS auto-stamped'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: GitakoColors.surfaceMuted, borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.photo_library_outlined),
              ),
              title: const Text('Choose from gallery'),
              subtitle: const Text('Pick an existing photo'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _maybeTagGps() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.always || perm == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        ref.read(recordControllerProvider.notifier).setGps(lat: pos.latitude, lng: pos.longitude);
      }
    } catch (_) {
      // GPS is best-effort; don't block the flow.
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordControllerProvider);
    final type = state.activityType;
    final hasText = _textController.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: GitakoSpacing.sm),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('RECORD · STEP 2/4',
                            style: TextStyle(
                              color: GitakoColors.textSecondary,
                              fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                            )),
                        Text('Speak or type',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const EnterprisePicker(),
                ],
              ),
              const SizedBox(height: GitakoSpacing.md),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: GitakoSpacing.md),
                  children: [
                    if (type != null)
                      Container(
                        padding: const EdgeInsets.all(GitakoSpacing.md),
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
                                color: GitakoColors.brandSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.flash_on, color: GitakoColors.brandDeep, size: 18),
                            ),
                            const SizedBox(width: GitakoSpacing.md),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('ACTIVITY',
                                    style: TextStyle(
                                      color: GitakoColors.textSecondary,
                                      fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                                    )),
                                Text(type.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: GitakoSpacing.md),
                    const Text('Speak what happened',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: GitakoSpacing.sm),
                    _SpeakBox(
                      listening: _listening,
                      level: _level,
                      speechAvailable: _speechReady,
                      speechError: _speechError,
                      text: _textController.text,
                      onToggleListen: _toggleListen,
                      onTypeToggle: () => setState(() => _useText = !_useText),
                      useText: _useText,
                      textController: _textController,
                      onTextChanged: (v) => ref.read(recordControllerProvider.notifier).setTranscript(v),
                    ),
                    const SizedBox(height: GitakoSpacing.md),
                    const PerformedByPicker(),
                    const SizedBox(height: GitakoSpacing.md),
                    const WeatherPicker(),
                    const SizedBox(height: GitakoSpacing.md),
                    const ActivityInputsPanel(),
                    const SizedBox(height: GitakoSpacing.md),
                    const Text('Photo evidence (optional)',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: GitakoSpacing.sm),
                    _PhotoTile(
                      path: state.photoPath,
                      onTap: state.photoPath == null ? _capturePhoto : () => _showPhotoSheet(state.photoPath!),
                      onClear: state.photoPath == null
                          ? null
                          : () => ref.read(recordControllerProvider.notifier).setPhoto(null),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: GitakoSpacing.md),
              Builder(builder: (_) {
                final missing = _missingRequiredFields(state);
                final hasInput = hasText || state.photoPath != null || state.attrs.isNotEmpty;
                final canContinue = hasInput && missing.isEmpty;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (missing.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Still needed: ${missing.join(', ')}',
                          style: const TextStyle(color: GitakoColors.warning, fontSize: 12),
                        ),
                      ),
                    PrimaryButton(
                      label: 'Continue',
                      onPressed: canContinue ? () => context.push('/record/review') : null,
                    ),
                  ],
                );
              }),
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _missingRequiredFields(state) {
    final fields = inputsFor(state.activityType);
    return [
      if (state.weather == null) 'Weather',
      for (final f in fields)
        if (f.required && (state.attrs[f.key] == null || state.attrs[f.key] == ''))
          f.label,
    ];
  }

  void _showPhotoSheet(String path) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Retake photo'),
              onTap: () {
                Navigator.of(context).pop();
                _capturePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remove photo'),
              onTap: () {
                ref.read(recordControllerProvider.notifier).setPhoto(null);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeakBox extends StatelessWidget {
  const _SpeakBox({
    required this.listening,
    required this.level,
    required this.speechAvailable,
    required this.speechError,
    required this.text,
    required this.onToggleListen,
    required this.onTypeToggle,
    required this.useText,
    required this.textController,
    required this.onTextChanged,
  });

  final bool listening;
  final double level;
  final bool speechAvailable;
  final String? speechError;
  final String text;
  final VoidCallback onToggleListen;
  final VoidCallback onTypeToggle;
  final bool useText;
  final TextEditingController textController;
  final ValueChanged<String> onTextChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFFF1ECFA),
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: const Color(0xFF8869C0), width: listening ? 1.6 : 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!useText) ...[
            SizedBox(
              height: 36,
              child: CustomPaint(
                size: Size.infinite,
                painter: _Waveform(active: listening, level: level),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (useText)
            TextField(
              controller: textController,
              maxLines: 3,
              onChanged: onTextChanged,
              decoration: const InputDecoration(
                hintText: 'Type what happened…',
                border: InputBorder.none,
              ),
            )
          else
            Text(
              text.isEmpty
                  ? (listening
                      ? 'Listening…'
                      : speechAvailable
                          ? 'Tap the mic and tell Gitako what happened.'
                          : 'Voice not available on this device. Tap Type below to enter notes.')
                  : text,
              style: const TextStyle(fontSize: 14, color: GitakoColors.textPrimary),
            ),
          if (speechError != null) ...[
            const SizedBox(height: 8),
            Text(
              speechError!,
              style: const TextStyle(color: GitakoColors.danger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: onToggleListen,
                borderRadius: BorderRadius.circular(40),
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: listening ? GitakoColors.danger : const Color(0xFF8869C0),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(listening ? Icons.stop : Icons.check, color: Colors.white, size: 22),
                ),
              ),
              const Spacer(),
              Row(
                children: const [
                  Icon(Icons.language, size: 14, color: GitakoColors.textSecondary),
                  SizedBox(width: 4),
                  Text('English',
                      style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                ],
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: onTypeToggle,
                child: Row(
                  children: [
                    Icon(useText ? Icons.mic : Icons.keyboard, size: 14, color: GitakoColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(useText ? 'Voice' : 'Type',
                        style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Waveform extends CustomPainter {
  _Waveform({required this.active, required this.level});
  final bool active;
  final double level; // 0..1

  @override
  void paint(Canvas canvas, Size size) {
    final color = active
        ? Color.lerp(const Color(0xFFB8AAD9), const Color(0xFF6B47BC), level.clamp(0.0, 1.0))!
        : const Color(0xFFB8AAD9);
    final paint = Paint()..color = color..strokeWidth = 2;
    final mid = size.height / 2;
    const barWidth = 3.0;
    final count = (size.width / (barWidth + 3)).floor();
    // Amplitude profile: centered bars taller, scaled by level when active.
    final amp = active ? (0.25 + 0.75 * level) : 0.4;
    for (var i = 0; i < count; i++) {
      final t = i / count;
      final shape = 1 - (2 * t - 1).abs();
      final h = 6 + (size.height - 12) * amp * shape;
      final x = i * (barWidth + 3);
      canvas.drawLine(Offset(x, mid - h / 2), Offset(x, mid + h / 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _Waveform old) =>
      old.active != active || old.level != level;
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.path, required this.onTap, this.onClear});
  final String? path;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    if (path == null) {
      return Material(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              border: Border.all(color: GitakoColors.border),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: GitakoColors.brandSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.camera_alt_outlined, color: GitakoColors.brandDeep),
                ),
                const SizedBox(height: 8),
                const Text('Take or choose photo', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                const Text('One tap — auto GPS stamp',
                    style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
    }
    // Has a photo — show the actual thumbnail with controls overlaid.
    return ClipRRect(
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image(
              image: FileImage(File(path!)),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: GitakoColors.surfaceMuted,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image_outlined, color: GitakoColors.textSecondary),
              ),
            ),
          ),
          Positioned(
            left: 8, bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text('Attached',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          Positioned(
            right: 8, top: 8,
            child: Row(
              children: [
                _RoundIconButton(icon: Icons.refresh, onTap: onTap),
                if (onClear != null) ...[
                  const SizedBox(width: 6),
                  _RoundIconButton(icon: Icons.close, onTap: onClear!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
      ),
    );
  }
}
