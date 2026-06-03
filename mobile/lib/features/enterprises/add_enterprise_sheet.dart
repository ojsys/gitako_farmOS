import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/sync/sync_engine.dart';
import '../auth/active_tenant.dart';
import '../onboarding/onboarding_state.dart';

/// Bottom sheet to add a new enterprise to the current farm.
/// Reuses the [EnterprisePick] list from onboarding.
class AddEnterpriseSheet extends ConsumerStatefulWidget {
  const AddEnterpriseSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddEnterpriseSheet(),
    );
  }

  @override
  ConsumerState<AddEnterpriseSheet> createState() => _AddEnterpriseSheetState();
}

class _AddEnterpriseSheetState extends ConsumerState<AddEnterpriseSheet> {
  EnterprisePick? _selected;
  bool _busy = false;

  // Flock (poultry) extras — power the broiler detail screen's targets +
  // revenue/profit projections (breed standards keyed off `breed`).
  String _breed = 'cobb_500';
  final _birds = TextEditingController(text: '1000');
  final _price = TextEditingController();

  @override
  void dispose() {
    _birds.dispose();
    _price.dispose();
    super.dispose();
  }

  static const _broilerBreeds = [
    ('cobb_500', 'Cobb 500'),
    ('ross_308', 'Ross 308'),
    ('', 'Other / local'),
  ];
  static const _layerBreeds = [
    ('isa_brown', 'ISA Brown'),
    ('lohmann_brown', 'Lohmann Brown'),
    ('', 'Other / local'),
  ];

  @override
  Widget build(BuildContext context) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    final crops = EnterprisePick.values.where((e) => e.kind == 'crop').toList();
    final livestock = EnterprisePick.values.where((e) => e.kind != 'crop').toList();
    final isFlock = _selected?.kind == 'flock';

    return Container(
      decoration: const BoxDecoration(
        color: GitakoColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(GitakoRadius.lg)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + GitakoSpacing.xl,
        top: GitakoSpacing.lg,
        left: GitakoSpacing.lg,
        right: GitakoSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Add Enterprise',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          const Text('What do you want to start tracking?',
              style: TextStyle(color: GitakoColors.textSecondary)),
          const SizedBox(height: GitakoSpacing.lg),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                const _SectionLabel('CROPS'),
                const SizedBox(height: GitakoSpacing.sm),
                _Grid(
                  picks: crops,
                  selected: _selected,
                  onSelect: (p) => setState(() => _selected = p),
                ),
                const SizedBox(height: GitakoSpacing.lg),
                const _SectionLabel('LIVESTOCK & FISH'),
                const SizedBox(height: GitakoSpacing.sm),
                _Grid(
                  picks: livestock,
                  selected: _selected,
                  onSelect: (p) => setState(() => _selected = p),
                ),
              ],
            ),
          ),
          if (isFlock) _flockExtras(),
          const SizedBox(height: GitakoSpacing.lg),
          ElevatedButton(
            onPressed: _selected == null || _busy || farm == null
                ? null
                : () => _add(farm.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: GitakoColors.brandDeep,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GitakoRadius.md)),
            ),
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text('Add ${_selected?.title ?? "Enterprise"}'),
          ),
        ],
      ),
    );
  }

  Widget _flockExtras() {
    final breeds = _selected?.code == 'layer' ? _layerBreeds : _broilerBreeds;
    final breedValue = breeds.any((b) => b.$1 == _breed) ? _breed : breeds.first.$1;
    InputDecoration dec(String label, {String? prefix}) => InputDecoration(
          labelText: label,
          prefixText: prefix,
          isDense: true,
          filled: true,
          fillColor: GitakoColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            borderSide: const BorderSide(color: GitakoColors.border),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: GitakoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionLabel('BATCH DETAILS'),
          const SizedBox(height: GitakoSpacing.sm),
          DropdownButtonFormField<String>(
            value: breedValue,
            decoration: dec('Breed'),
            items: [
              for (final b in breeds)
                DropdownMenuItem(value: b.$1, child: Text(b.$2)),
            ],
            onChanged: (v) => setState(() => _breed = v ?? ''),
          ),
          const SizedBox(height: GitakoSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _birds,
                  keyboardType: TextInputType.number,
                  decoration: dec('Birds stocked'),
                ),
              ),
              const SizedBox(width: GitakoSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: dec('Sale price / kg', prefix: '₦'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Breed sets the target weight, FCR & mortality curves. Sale price '
            'powers the projected revenue & profit on the batch screen.',
            style: TextStyle(color: GitakoColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> _add(String farmId) async {
    final pick = _selected!;
    setState(() => _busy = true);

    try {
      final entRepo = ref.read(enterpriseRepositoryProvider);
      final sync = ref.read(syncEngineProvider);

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
        final price = double.tryParse(_price.text.trim());
        attrs = {
          'kind': pick.code,
          if (_breed.isNotEmpty) 'breed': _breed,
          'bird_count': int.tryParse(_birds.text.trim()) ?? 1000,
          'stocking_date': todayStr,
          if (price != null && price > 0) 'sale_price_per_kg': price,
        };
      }

      await entRepo.createLocal(
        tenantId: farmId,
        farmId: farmId,
        type: type,
        name: pick.title,
        attrs: attrs,
      );

      unawaited(sync.requestSync());
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added ${pick.title} to your farm')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: GitakoColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
          color: GitakoColors.textSecondary,
          fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600,
        ));
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.picks, required this.selected, required this.onSelect});
  final List<EnterprisePick> picks;
  final EnterprisePick? selected;
  final ValueChanged<EnterprisePick> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: picks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 80,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (_, i) {
        final p = picks[i];
        final isSelected = selected == p;
        final iconColor = _accentFor(p);
        return Material(
          color: isSelected
              ? (p.kind == 'crop' ? GitakoColors.brandSoft : const Color(0xFFFBEFD7))
              : GitakoColors.surface,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          child: InkWell(
            onTap: () => onSelect(p),
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            child: Container(
              padding: const EdgeInsets.all(GitakoSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GitakoRadius.md),
                border: Border.all(
                  color: isSelected ? GitakoColors.brandDeep : GitakoColors.border,
                  width: isSelected ? 1.2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: iconColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_iconFor(p), color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: GitakoSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(p.title,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(p.subtitle,
                            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 10),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _iconFor(EnterprisePick p) {
    switch (p) {
      case EnterprisePick.broilers:
      case EnterprisePick.layers:
        return Icons.egg_outlined;
      case EnterprisePick.fish:
        return Icons.set_meal;
      case EnterprisePick.cattle:
      case EnterprisePick.goats:
      case EnterprisePick.sheep:
      case EnterprisePick.pigs:
        return Icons.pets;
      case EnterprisePick.processing:
        return Icons.factory_outlined;
      default:
        return Icons.grass;
    }
  }

  Color _accentFor(EnterprisePick p) {
    if (p.kind == 'crop') return GitakoColors.brandDeep;
    if (p.kind == 'fish') return const Color(0xFF7B6CD3);
    return const Color(0xFF624A2F);
  }
}
