import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import 'enterprise_picker.dart';
import 'record_state.dart';

/// Step 1 of 4 — matches /screens_download/mobile_record/_ Pick activity.png,
/// with the Crops / Livestock tab split added per UX feedback. The active tab
/// follows the current enterprise's kind on first render; user can switch.
class PickActivityScreen extends ConsumerStatefulWidget {
  const PickActivityScreen({super.key});

  @override
  ConsumerState<PickActivityScreen> createState() => _PickActivityScreenState();
}

class _PickActivityScreenState extends ConsumerState<PickActivityScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  static const _crops = 'crop_cycle';
  // The Livestock tab serves poultry (flock) or livestock (herd) activities,
  // following the active enterprise's kind.
  late final String _livestockKind;

  @override
  void initState() {
    super.initState();
    final kind = ref.read(recordControllerProvider).enterpriseKind;
    // The second tab serves whatever the active non-crop enterprise records.
    _livestockKind =
        (kind == 'herd' || kind == 'pond' || kind == 'processing_line') ? kind : 'flock';
    _tabs = TabController(
      length: 2,
      vsync: this,
      initialIndex: kind == _crops ? 0 : 1,
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordControllerProvider);
    final isFromTask = state.taskId != null;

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
                    icon: const Icon(Icons.close),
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
                      children: [
                        Text(isFromTask ? 'COMPLETE TASK · STEP 1/4' : 'RECORD · STEP 1/4',
                            style: const TextStyle(
                              color: GitakoColors.textSecondary,
                              fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                            )),
                        Text(isFromTask ? 'Record ${state.taskLabel}' : 'What did you do?',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (!isFromTask) const EnterprisePicker(),
                ],
              ),
              const SizedBox(height: GitakoSpacing.md),
              if (!isFromTask) ...[
                _TabSwitcher(controller: _tabs),
                const SizedBox(height: GitakoSpacing.md),
              ],
              const Text('Tap a picture below or hold the mic to speak.',
                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
              const SizedBox(height: GitakoSpacing.md),
              Expanded(
                child: isFromTask
                    ? _ActivityGrid(kind: state.enterpriseKind, onPick: _onPick)
                    : TabBarView(
                        controller: _tabs,
                        children: [
                          _ActivityGrid(kind: _crops, onPick: _onPick),
                          _ActivityGrid(kind: _livestockKind, onPick: _onPick),
                        ],
                      ),
              ),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('OR',
                        style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: GitakoSpacing.md),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    final kind = _tabs.index == 0 ? _crops : _livestockKind;
                    final activities = ActivityType.forEnterpriseKind(kind);
                    if (activities.isNotEmpty) _onPick(activities.first);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8869C0),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.mic, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text('Hold to talk — Gitako will figure it out',
                          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text('Voice supports English · Hausa · Yorùbá · Igbo · Pidgin',
                    style: TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
              ),
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  void _onPick(ActivityType type) {
    ref.read(recordControllerProvider.notifier).setActivityType(type);
    context.push('/record/speak');
  }
}

class _TabSwitcher extends StatelessWidget {
  const _TabSwitcher({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: GitakoColors.surfaceMuted,
        borderRadius: BorderRadius.circular(40),
      ),
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          return Row(
            children: [
              _TabButton(
                label: 'Crops', icon: Icons.grass,
                active: controller.index == 0,
                onTap: () => controller.animateTo(0),
              ),
              _TabButton(
                label: 'Livestock', icon: Icons.egg_outlined,
                active: controller.index == 1,
                onTap: () => controller.animateTo(1),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: active ? GitakoColors.brandDeep : Colors.transparent,
        borderRadius: BorderRadius.circular(40),
        child: InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: active ? Colors.white : GitakoColors.textPrimary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? Colors.white : GitakoColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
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

class _ActivityGrid extends StatelessWidget {
  const _ActivityGrid({required this.kind, required this.onPick});
  final String kind;
  final ValueChanged<ActivityType> onPick;

  @override
  Widget build(BuildContext context) {
    final activities = ActivityType.forEnterpriseKind(kind);
    return GridView.builder(
      itemCount: activities.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (_, i) => _ActivityTile(
        activity: activities[i],
        onTap: () => onPick(activities[i]),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity, required this.onTap});
  final ActivityType activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GitakoColors.surface,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: GitakoColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_iconFor(activity), color: GitakoColors.textPrimary, size: 22),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  activity.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(ActivityType t) {
    switch (t) {
      case ActivityType.feed: return Icons.local_drink_outlined;
      case ActivityType.water: return Icons.water_drop_outlined;
      case ActivityType.mortality: return Icons.warning_amber_outlined;
      case ActivityType.vaccinate: return Icons.medical_services_outlined;
      case ActivityType.weigh: return Icons.scale_outlined;
      case ActivityType.eggs: return Icons.egg_outlined;
      case ActivityType.medicate: return Icons.medication_outlined;
      case ActivityType.sellFlock:
      case ActivityType.sellCrop:
        return Icons.shopping_cart_outlined;
      case ActivityType.landPrep: return Icons.agriculture_outlined;
      case ActivityType.planting: return Icons.grass;
      case ActivityType.fertilizing: return Icons.science_outlined;
      case ActivityType.spraying: return Icons.water_drop_outlined;
      case ActivityType.weeding: return Icons.cut_outlined;
      case ActivityType.harvesting: return Icons.eco;
      case ActivityType.scouting: return Icons.visibility_outlined;
      // Livestock (herd)
      case ActivityType.feedHerd: return Icons.local_drink_outlined;
      case ActivityType.waterHerd: return Icons.water_drop_outlined;
      case ActivityType.vaccinateHerd: return Icons.medical_services_outlined;
      case ActivityType.dewormHerd: return Icons.vaccines_outlined;
      case ActivityType.weighHerd: return Icons.scale_outlined;
      case ActivityType.matingHerd: return Icons.favorite_outline;
      case ActivityType.parturitionHerd: return Icons.child_friendly_outlined;
      case ActivityType.weaningHerd: return Icons.pets_outlined;
      case ActivityType.mortalityHerd: return Icons.warning_amber_outlined;
      case ActivityType.sellHerd: return Icons.shopping_cart_outlined;
      // Aquaculture (pond)
      case ActivityType.feedPond: return Icons.local_drink_outlined;
      case ActivityType.waterChangePond: return Icons.water_outlined;
      case ActivityType.samplePond: return Icons.scale_outlined;
      case ActivityType.waterQualityPond: return Icons.science_outlined;
      case ActivityType.gradePond: return Icons.sort_outlined;
      case ActivityType.mortalityPond: return Icons.warning_amber_outlined;
      case ActivityType.harvestPond: return Icons.set_meal_outlined;
      case ActivityType.sellPond: return Icons.shopping_cart_outlined;
      // Agro-processing
      case ActivityType.processRun: return Icons.factory_outlined;
      case ActivityType.sellProcessed: return Icons.shopping_cart_outlined;
      case ActivityType.pen:
      case ActivityType.penHerd:
        return Icons.house_outlined;
      case ActivityType.otherFlock:
      case ActivityType.otherCrop:
      case ActivityType.otherHerd:
      case ActivityType.otherPond:
      case ActivityType.otherProcessing:
        return Icons.more_horiz_outlined;
    }
  }
}
