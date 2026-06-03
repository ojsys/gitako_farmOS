import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/repositories/farm_repository.dart';
import '../../data/sync/sync_engine.dart';
import 'onboarding_state.dart';

/// Final step — matches /screens_download/onboarding_farm_setup/_ All set.png.
///
/// On mount, commits all collected onboarding data locally (Farm + Enterprises
/// + StaffMemberships), enqueues outbox writes, kicks a sync, then shows a
/// summary card. "Go to Today's Farm Work" routes to home.
class AllSetScreen extends ConsumerStatefulWidget {
  const AllSetScreen({super.key});

  @override
  ConsumerState<AllSetScreen> createState() => _AllSetScreenState();
}

class _AllSetScreenState extends ConsumerState<AllSetScreen> {
  bool _committing = true;
  String? _error;
  String? _farmId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _commit());
  }

  Future<void> _commit() async {
    final state = ref.read(onboardingProvider);
    final farmRepo = ref.read(farmRepositoryProvider);
    final entRepo = ref.read(enterpriseRepositoryProvider);
    final sync = ref.read(syncEngineProvider);

    try {
      final farmId = await farmRepo.createFarm(
        name: state.farmName.isEmpty ? "Musa's Farm" : state.farmName,
        lat: state.lat,
        lng: state.lng,
        addressText: state.addressText,
        region: state.region,
      );
      // The active tenant must be set before any sync push happens, since
      // enterprises live under this farm's tenant scope.
      sync.setTenant(farmId);

      for (final pick in state.enterprises) {
        final String type;
        final Map<String, dynamic> attrs;
        final todayStr = DateTime.now().toIso8601String().split('T').first;

        if (pick.kind == 'crop') {
          type = 'crop_cycle';
          attrs = {
            'crop': pick.code,
            'area_ha': 1.0,
            'planting_date': todayStr,
          };
        } else if (pick.kind == 'livestock') {
          type = 'herd';
          attrs = {
            'species': pick.code,
            'herd_size': 10,
            'acquisition_date': todayStr,
          };
        } else if (pick.kind == 'fish') {
          type = 'pond';
          attrs = {
            'species': 'catfish',
            'fingerling_count': 500,
            'stocking_date': todayStr,
          };
        } else if (pick.kind == 'processing') {
          type = 'processing_line';
          attrs = {
            'process': pick.code,
            'started_on': todayStr,
          };
        } else {
          type = 'flock';
          attrs = {
            'kind': pick.code,
            'bird_count': 100,
            'stocking_date': todayStr,
          };
        }
        await entRepo.createLocal(
          tenantId: farmId,
          farmId: farmId,
          type: type,
          name: pick.title,
          attrs: attrs,
        );
      }

      for (final invite in state.invites) {
        await farmRepo.inviteStaff(
          farmId: farmId,
          phone: invite.phone,
          role: invite.role,
          fullName: invite.name,
        );
      }

      sync.setTenant(farmId);
      unawaited(sync.requestSync());

      setState(() {
        _farmId = farmId;
        _committing = false;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _committing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);

    if (_committing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(GitakoSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: GitakoColors.danger, size: 48),
              const SizedBox(height: GitakoSpacing.md),
              const Text("Couldn't save your farm",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(_error!, textAlign: TextAlign.center,
                  style: const TextStyle(color: GitakoColors.textSecondary)),
              const SizedBox(height: GitakoSpacing.lg),
              ElevatedButton(
                onPressed: () => setState(() {
                  _committing = true;
                  _error = null;
                  _commit();
                }),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [GitakoColors.background, GitakoColors.brandSoft],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
            child: Column(
              children: [
                const SizedBox(height: GitakoSpacing.xxl),
                Container(
                  width: 80, height: 80,
                  decoration: const BoxDecoration(
                    color: GitakoColors.brandDeep,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 40),
                ),
                const SizedBox(height: GitakoSpacing.lg),
                const Text("You're ready to farm.",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                const Text(
                  "Your farm is set up. We'll generate a 28-task season calendar from your enterprises and weather.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: GitakoSpacing.xl),
                _SummaryCard(state: state),
                const Spacer(),
                SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(syncEngineProvider).setTenant(_farmId);
                      context.go('/home');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GitakoColors.brandDeep,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chevron_right, size: 18),
                        Text("Go to Today's Farm Work",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Take the 2-min tour first',
                      style: TextStyle(color: GitakoColors.textPrimary)),
                ),
                const SizedBox(height: GitakoSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state});
  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final entLabel = state.enterprises.map((e) => e.title).take(3).join(', ');
    final inviteLabel = state.invites.isEmpty
        ? null
        : state.invites.map((i) => i.name.isEmpty ? i.phone : i.name).take(3).join(' · ');

    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SET UP',
              style: TextStyle(
                color: GitakoColors.textSecondary,
                fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: GitakoSpacing.sm),
          _Row(icon: Icons.layers, title: state.farmName, sub: _ownLabel(state)),
          _Row(
            icon: Icons.location_on,
            title: state.region.isNotEmpty ? state.region : 'GPS captured',
            sub: state.lat != null
                ? '${state.lat!.toStringAsFixed(3)}, ${state.lng!.toStringAsFixed(3)}'
                : 'No location',
          ),
          _Row(
            icon: Icons.eco,
            title: '${state.enterprises.length} enterprise${state.enterprises.length == 1 ? '' : 's'}',
            sub: entLabel,
          ),
          if (inviteLabel != null)
            _Row(
              icon: Icons.group_outlined,
              title: '${state.invites.length} invite${state.invites.length == 1 ? '' : 's'} sent',
              sub: inviteLabel,
            ),
          _Row(
            icon: Icons.language,
            title: _languageLabel(state.language),
            sub: 'Voice ready',
          ),
        ],
      ),
    );
  }

  String _ownLabel(OnboardingState s) {
    final season = '2026 wet';
    final tenure = switch (s.landTenure) {
      LandTenure.owned => 'Owned',
      LandTenure.leased => 'Leased',
      LandTenure.family => 'Family',
      LandTenure.scheme => 'Scheme',
    };
    return '$tenure · $season';
  }

  String _languageLabel(String code) {
    switch (code) {
      case 'ha':
        return 'Hausa';
      case 'yo':
        return 'Yorùbá';
      case 'ig':
        return 'Igbo';
      case 'pi':
        return 'Pidgin';
      default:
        return 'English';
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: GitakoColors.brandSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: GitakoColors.brandDeep, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Text(sub,
              style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

void unawaited(Future<void> _) {}
