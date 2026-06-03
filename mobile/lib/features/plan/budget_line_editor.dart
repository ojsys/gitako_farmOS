import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart' as uuid_pkg;

import '../../core/theme.dart';
import '../../data/repositories/enterprise_plan_repository.dart';

/// Result of editing a budget line. `delete=true` means remove the line.
class BudgetLineEditorResult {
  BudgetLineEditorResult({this.line, this.delete = false});
  final BudgetLine? line;
  final bool delete;
}

/// Modal sheet for adding or editing one budget category. Saves are committed
/// by the caller after pop — this widget is a pure input form.
class BudgetLineEditor extends StatefulWidget {
  const BudgetLineEditor({super.key, this.existing});
  final BudgetLine? existing;

  @override
  State<BudgetLineEditor> createState() => _BudgetLineEditorState();
}

class _BudgetLineEditorState extends State<BudgetLineEditor> {
  static const _uuid = uuid_pkg.Uuid();
  late final TextEditingController _label;
  late final TextEditingController _amount;
  late String _icon;

  static const _icons = <String, ({IconData icon, String label})>{
    'tractor': (icon: Icons.agriculture_outlined, label: 'Tractor'),
    'seed':    (icon: Icons.science_outlined,     label: 'Seed / fertilizer'),
    'leaf':    (icon: Icons.eco_outlined,         label: 'Agrochemical'),
    'team':    (icon: Icons.groups_outlined,      label: 'Labour'),
    'cart':    (icon: Icons.local_shipping_outlined, label: 'Transport'),
    'bag':     (icon: Icons.shopping_bag_outlined,   label: 'Storage / bag'),
    'chicken': (icon: Icons.cruelty_free,          label: 'Poultry'),
    'syringe': (icon: Icons.medical_services_outlined, label: 'Vet / vaccine'),
    'water':   (icon: Icons.water_drop_outlined,   label: 'Water'),
    'more':    (icon: Icons.more_horiz,            label: 'Other'),
  };

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _label = TextEditingController(text: e?.label ?? '');
    _amount = TextEditingController(
      text: e == null ? '' : (e.plannedKobo / 100).toStringAsFixed(0),
    );
    _icon = e?.icon ?? 'more';
  }

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final amountNaira = double.tryParse(_amount.text.trim());
    if (_label.text.trim().isEmpty || amountNaira == null || amountNaira < 0) return;
    Navigator.of(context).pop(
      BudgetLineEditorResult(
        line: BudgetLine(
          id: widget.existing?.id ?? _uuid.v4(),
          label: _label.text.trim(),
          icon: _icon,
          plannedKobo: (amountNaira * 100).round(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Add budget line' : 'Edit budget line',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: GitakoSpacing.md),
            TextField(
              controller: _label,
              autofocus: widget.existing == null,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g. Fertilizer · Labour · Transport',
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Planned amount (₦)',
                prefixText: '₦',
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
            const Text('Icon',
                style: TextStyle(
                    color: GitakoColors.textSecondary, fontSize: 12,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in _icons.entries)
                  ChoiceChip(
                    avatar: Icon(entry.value.icon, size: 14,
                        color: _icon == entry.key
                            ? GitakoColors.textOnDark
                            : GitakoColors.textPrimary),
                    label: Text(entry.value.label),
                    selected: _icon == entry.key,
                    onSelected: (_) => setState(() => _icon = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: GitakoSpacing.lg),
            Row(
              children: [
                if (widget.existing != null)
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(
                      BudgetLineEditorResult(delete: true),
                    ),
                    icon: const Icon(Icons.delete_outline, color: GitakoColors.danger),
                    label: const Text('Delete',
                        style: TextStyle(color: GitakoColors.danger)),
                  ),
                const Spacer(),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
