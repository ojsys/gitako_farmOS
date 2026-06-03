import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import 'record_state.dart';

/// Three-button required weather selector shown on every activity Speak screen.
/// Server expects: just_rained · about_to_rain · clear.
class WeatherPicker extends ConsumerWidget {
  const WeatherPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(recordControllerProvider).weather;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.cloud_outlined, size: 14, color: GitakoColors.textSecondary),
              SizedBox(width: 6),
              Text('WEATHER · REQUIRED',
                  style: TextStyle(
                    color: GitakoColors.textSecondary,
                    fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: GitakoSpacing.sm),
          Row(
            children: [
              _Choice(
                code: 'just_rained',
                label: 'Just rained',
                icon: Icons.water_drop_outlined,
                color: const Color(0xFF1F6F8B),
                selected: current == 'just_rained',
                onTap: () => ref.read(recordControllerProvider.notifier).setWeather('just_rained'),
              ),
              const SizedBox(width: 8),
              _Choice(
                code: 'about_to_rain',
                label: 'About to rain',
                icon: Icons.cloud_queue,
                color: const Color(0xFFB8761F),
                selected: current == 'about_to_rain',
                onTap: () => ref.read(recordControllerProvider.notifier).setWeather('about_to_rain'),
              ),
              const SizedBox(width: 8),
              _Choice(
                code: 'clear',
                label: 'Clear',
                icon: Icons.wb_sunny_outlined,
                color: const Color(0xFFB8761F),
                selected: current == 'clear',
                onTap: () => ref.read(recordControllerProvider.notifier).setWeather('clear'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.code,
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String code;
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? color.withValues(alpha: 0.12) : GitakoColors.surfaceMuted,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              border: Border.all(
                color: selected ? color : Colors.transparent,
                width: 1.4,
              ),
            ),
            child: Column(
              children: [
                Icon(icon, color: selected ? color : GitakoColors.textPrimary, size: 22),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    color: selected ? color : GitakoColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
