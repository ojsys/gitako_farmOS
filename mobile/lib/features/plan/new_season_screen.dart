import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/sync/sync_engine.dart';
import '../auth/active_tenant.dart';
import '../onboarding/onboarding_state.dart';

/// "Plan a new season" — create a crop enterprise from a planting date. On save
/// the backend auto-generates the GAP task schedule for that crop, which the
/// farmer then edits in the Plan → Calendar tab.
class NewSeasonScreen extends ConsumerStatefulWidget {
  const NewSeasonScreen({super.key});

  @override
  ConsumerState<NewSeasonScreen> createState() => _NewSeasonScreenState();
}

class _NewSeasonScreenState extends ConsumerState<NewSeasonScreen> {
  EnterprisePick _crop = EnterprisePick.maize;
  DateTime _plantingDate = DateTime.now();
  final _name = TextEditingController();
  final _area = TextEditingController(text: '1.0');
  bool _saving = false;

  static final _crops =
      EnterprisePick.values.where((e) => e.kind == 'crop').toList();

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _plantingDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _plantingDate = picked);
  }

  Future<void> _save() async {
    final farm = ref.read(activeFarmProvider).asData?.value;
    if (farm == null) return;
    final area = double.tryParse(_area.text.trim()) ?? 1.0;
    final name = _name.text.trim().isNotEmpty
        ? _name.text.trim()
        : '${_crop.title} · ${DateFormat('MMM yyyy').format(_plantingDate)}';

    setState(() => _saving = true);
    try {
      await ref.read(enterpriseRepositoryProvider).createLocal(
            tenantId: farm.id,
            farmId: farm.id,
            type: 'crop_cycle',
            name: name,
            attrs: {
              'crop': _crop.code,
              'area_ha': area,
              'planting_date': _ymd(_plantingDate),
            },
          );
      // Push the new enterprise so its server-side plan (+ auto-generated
      // budget & GAP tasks) exists by the time the Plan screen loads it.
      // Best-effort: if offline, the Plan screen retries after the next sync.
      try {
        await ref.read(syncEngineProvider).requestSync();
      } catch (_) {/* offline — fine */}
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name created — tasks generated')),
      );
      context.pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t create the season — try again')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GitakoColors.background,
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/plan'),
        ),
        title: const Text('Plan a new season',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        children: [
          const _Label('CROP'),
          const SizedBox(height: GitakoSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _crops)
                ChoiceChip(
                  label: Text(c.title),
                  selected: _crop == c,
                  onSelected: (_) => setState(() => _crop = c),
                  selectedColor: GitakoColors.brandSoft,
                  labelStyle: TextStyle(
                    color: _crop == c ? GitakoColors.brandDeep : GitakoColors.textPrimary,
                    fontWeight: _crop == c ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.lg),

          const _Label('PLANTING DATE'),
          const SizedBox(height: GitakoSpacing.sm),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            child: Container(
              padding: const EdgeInsets.all(GitakoSpacing.md),
              decoration: BoxDecoration(
                color: GitakoColors.surface,
                borderRadius: BorderRadius.circular(GitakoRadius.md),
                border: Border.all(color: GitakoColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 18,
                      color: GitakoColors.brandDeep),
                  const SizedBox(width: GitakoSpacing.md),
                  Text(DateFormat('EEEE, d MMMM yyyy').format(_plantingDate),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text('The season calendar and all GAP activities are generated '
              'from this date. You can edit them after.',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
          const SizedBox(height: GitakoSpacing.lg),

          const _Label('AREA (HECTARES)'),
          const SizedBox(height: GitakoSpacing.sm),
          TextField(
            controller: _area,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _fieldDecoration('e.g. 1.5'),
          ),
          const SizedBox(height: GitakoSpacing.lg),

          const _Label('NAME (OPTIONAL)'),
          const SizedBox(height: GitakoSpacing.sm),
          TextField(
            controller: _name,
            decoration: _fieldDecoration('${_crop.title} · ${DateFormat('MMM yyyy').format(_plantingDate)}'),
          ),
          const SizedBox(height: GitakoSpacing.xl),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: GitakoColors.brandDeep,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _saving
                  ? const SizedBox(height: 18, width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Create season & generate tasks'),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: GitakoColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          borderSide: const BorderSide(color: GitakoColors.border),
        ),
      );

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
        color: GitakoColors.textSecondary,
        fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600,
      ));
}
