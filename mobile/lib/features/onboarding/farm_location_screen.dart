import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/onboarding_shell.dart';
import 'onboarding_state.dart';

/// Step 4 of 6 — matches /screens_download/onboarding_farm_setup/_ Farm location.png.
///
/// v1 ships GPS pin only. Polygon drawing + address geocoding land in a
/// follow-up — the design's "Polygon drawn / GPS pin / Type address" chips
/// are shown to telegraph the intent, with GPS pin as the working path.
class FarmLocationScreen extends ConsumerStatefulWidget {
  const FarmLocationScreen({super.key});

  @override
  ConsumerState<FarmLocationScreen> createState() => _FarmLocationScreenState();
}

class _FarmLocationScreenState extends ConsumerState<FarmLocationScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _useGps() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final allowed = await _ensurePermission();
      if (!allowed) {
        setState(() => _error = 'Location permission denied.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      ref.read(onboardingProvider.notifier).setLocation(lat: pos.latitude, lng: pos.longitude);
    } catch (e) {
      setState(() => _error = "Couldn't read GPS: $e");
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _ensurePermission() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return perm == LocationPermission.always || perm == LocationPermission.whileInUse;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final hasPin = state.lat != null && state.lng != null;

    return OnboardingShell(
      step: 4,
      totalSteps: 6,
      pillLabel: 'Where',
      title: 'Where is your farm?',
      subtitle:
          'Drop a pin, draw the boundary, or just speak it. We use this for weather alerts and nearby help.',
      primaryLabel: hasPin ? 'Confirm location' : 'Use my GPS',
      busy: _busy,
      onPrimary: hasPin ? () => context.push('/onboarding/enterprises') : _useGps,
      bottomCaption: 'We never share your exact location without your consent.',
      child: ListView(
        children: [
          _MapPreview(lat: state.lat, lng: state.lng),
          const SizedBox(height: GitakoSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                icon: Icons.crop_square_outlined,
                label: 'Polygon drawn',
                tone: _ChipTone.subtleDisabled,
              ),
              _Chip(
                icon: Icons.location_on_outlined,
                label: 'GPS pin',
                tone: hasPin ? _ChipTone.success : _ChipTone.neutral,
              ),
              _Chip(
                icon: Icons.edit_outlined,
                label: 'Type address',
                tone: _ChipTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          Container(
            padding: const EdgeInsets.all(GitakoSpacing.md),
            decoration: BoxDecoration(
              color: const Color(0xFFF1ECFA),
              borderRadius: BorderRadius.circular(GitakoRadius.md),
            ),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8869C0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.mic, color: Colors.white, size: 18),
                ),
                const SizedBox(width: GitakoSpacing.md),
                const Expanded(
                  child: Text(
                    "Can't find your place? Speak it: \"Kwoi village, past the borehole.\"",
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: GitakoSpacing.sm),
            Text(_error!, style: const TextStyle(color: GitakoColors.danger, fontSize: 13)),
          ],
          if (hasPin) ...[
            const SizedBox(height: GitakoSpacing.md),
            TextButton.icon(
              icon: const Icon(Icons.refresh, size: 16),
              onPressed: _useGps,
              label: const Text('Update GPS'),
            ),
          ],
        ],
      ),
    );
  }
}

enum _ChipTone { success, neutral, subtleDisabled }

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.tone});
  final IconData icon;
  final String label;
  final _ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      _ChipTone.success => (GitakoColors.brandSoft, GitakoColors.brandDeep),
      _ChipTone.neutral => (GitakoColors.surface, GitakoColors.textPrimary),
      _ChipTone.subtleDisabled => (GitakoColors.surface, GitakoColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({this.lat, this.lng});
  final double? lat;
  final double? lng;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFA9C39C),
          borderRadius: BorderRadius.circular(GitakoRadius.lg),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _FieldMapPainter())),
            if (lat != null && lng != null)
              Positioned(
                left: 12, top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: GitakoColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, size: 12, color: GitakoColors.brandDeep),
                      const SizedBox(width: 4),
                      Text('${lat!.toStringAsFixed(3)}°N · ${lng!.toStringAsFixed(3)}°E',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            const Positioned(
              right: 12, bottom: 12,
              child: _AreaChip(area: '— ha'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AreaChip extends StatelessWidget {
  const _AreaChip({required this.area});
  final String area;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: GitakoColors.brandDeep,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('AREA',
              style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 0.8)),
          const SizedBox(width: 6),
          Text(area,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _FieldMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final water = Paint()..color = const Color(0xFFA6CCE6);
    final path = Path()
      ..moveTo(0, size.height * 0.35)
      ..quadraticBezierTo(size.width / 2, size.height * 0.25,
          size.width, size.height * 0.4)
      ..lineTo(size.width, size.height * 0.5)
      ..quadraticBezierTo(size.width / 2, size.height * 0.35,
          0, size.height * 0.45)
      ..close();
    canvas.drawPath(path, water);

    final dashed = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final dashPath = Path();
    const dashWidth = 8.0;
    const gap = 6.0;
    var x = 0.0;
    while (x < size.width) {
      dashPath.moveTo(x, size.height * 0.78);
      dashPath.lineTo(x + dashWidth, size.height * 0.76);
      x += dashWidth + gap;
    }
    canvas.drawPath(dashPath, dashed);

    // Center "plot"
    final plotPaint = Paint()..color = const Color(0xFF4F8E5C);
    final plot = Path()
      ..moveTo(size.width * 0.42, size.height * 0.35)
      ..lineTo(size.width * 0.7, size.height * 0.45)
      ..lineTo(size.width * 0.62, size.height * 0.72)
      ..lineTo(size.width * 0.35, size.height * 0.6)
      ..close();
    canvas.drawPath(plot, plotPaint);
    final plotBorder = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(plot, plotBorder);
    // Vertices
    for (final pt in [
      Offset(size.width * 0.42, size.height * 0.35),
      Offset(size.width * 0.7, size.height * 0.45),
      Offset(size.width * 0.62, size.height * 0.72),
      Offset(size.width * 0.35, size.height * 0.6),
    ]) {
      canvas.drawCircle(pt, 5, Paint()..color = Colors.white);
      canvas.drawCircle(pt, 5, plotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
