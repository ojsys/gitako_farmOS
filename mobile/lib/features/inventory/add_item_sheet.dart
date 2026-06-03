import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/repositories/inventory_repository.dart';

/// Bottom sheet to create a new InventoryItem.
class AddItemSheet extends ConsumerStatefulWidget {
  const AddItemSheet({super.key, required this.farmId});
  final String farmId;

  static Future<void> show(BuildContext context, {required String farmId}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GitakoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddItemSheet(farmId: farmId),
      ),
    );
  }

  @override
  ConsumerState<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends ConsumerState<AddItemSheet> {
  final _name = TextEditingController();
  final _unit = TextEditingController(text: 'bags');
  final _reorder = TextEditingController(text: '0');
  String _category = 'fertilizer';
  bool _busy = false;

  static const _categories = [
    ('seed', 'Seed'),
    ('fertilizer', 'Fertilizer'),
    ('pesticide', 'Pesticide / agrochem'),
    ('feed', 'Feed'),
    ('vet', 'Vet supplies'),
    ('produce', 'Harvested produce'),
    ('livestock', 'Live animals'),
    ('supplies', 'Tools & supplies'),
    ('other', 'Other'),
  ];

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _reorder.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref.read(inventoryRepositoryProvider).createItem(
            tenantId: widget.farmId,
            farmId: widget.farmId,
            name: name,
            category: _category,
            unit: _unit.text.trim().isEmpty ? 'unit' : _unit.text.trim(),
            reorderLevel: double.tryParse(_reorder.text) ?? 0,
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
            const Text('Add inventory item',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: GitakoSpacing.lg),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'NPK 20-10-10, Grower feed, Newcastle vaccine…',
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
            DropdownButtonFormField<String>(
              value: _category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final (code, label) in _categories)
                  DropdownMenuItem(value: code, child: Text(label)),
              ],
              onChanged: (v) => setState(() => _category = v ?? 'other'),
            ),
            const SizedBox(height: GitakoSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _unit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      hintText: 'bags · kg · L · doses · birds',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _reorder,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Reorder level',
                      hintText: '0 = no alert',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: GitakoSpacing.lg),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _busy ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: GitakoColors.brandDeep,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Add item', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
          ],
        ),
      ),
    );
  }
}
