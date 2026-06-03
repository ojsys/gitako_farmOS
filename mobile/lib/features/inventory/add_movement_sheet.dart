import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/inventory_repository.dart';

/// Record a stock movement: receipt / issue / transfer / adjustment.
class AddMovementSheet extends ConsumerStatefulWidget {
  const AddMovementSheet({super.key, required this.farmId});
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
        child: AddMovementSheet(farmId: farmId),
      ),
    );
  }

  @override
  ConsumerState<AddMovementSheet> createState() => _AddMovementSheetState();
}

class _AddMovementSheetState extends ConsumerState<AddMovementSheet> {
  String _op = 'receipt';
  String? _itemId;
  String? _storeId;
  String? _destStoreId; // for transfers
  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _qty.dispose();
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final qty = double.tryParse(_qty.text);
    if (_itemId == null || _storeId == null || qty == null || qty <= 0) return;
    if (_op == 'transfer' && (_destStoreId == null || _destStoreId == _storeId)) return;
    setState(() => _busy = true);
    try {
      final repo = ref.read(inventoryRepositoryProvider);
      final costKobo = (double.tryParse(_cost.text) ?? 0) * 100;
      if (_op == 'transfer') {
        // Issue movements paired by transfer_pair_id (UUID created client-side).
        final pairId = DateTime.now().microsecondsSinceEpoch.toString();
        await repo.recordMovement(
          tenantId: widget.farmId, itemId: _itemId!, storeId: _storeId!,
          op: 'transfer', qty: -qty, transferPairId: pairId,
          notes: _notes.text.trim(),
        );
        await repo.recordMovement(
          tenantId: widget.farmId, itemId: _itemId!, storeId: _destStoreId!,
          op: 'transfer', qty: qty, transferPairId: pairId,
          notes: _notes.text.trim(),
        );
      } else {
        await repo.recordMovement(
          tenantId: widget.farmId, itemId: _itemId!, storeId: _storeId!,
          op: _op, qty: qty, unitCostKobo: costKobo.round(),
          notes: _notes.text.trim(),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(itemsByFarmProvider(widget.farmId)).asData?.value ?? const [];
    final stores = ref.watch(storesByFarmProvider(widget.farmId)).asData?.value ?? const [];
    final isTransfer = _op == 'transfer';
    final isReceiptish = _op == 'receipt' || _op == 'adjustment';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Record movement',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: GitakoSpacing.md),
            _OpToggle(value: _op, onChanged: (v) => setState(() => _op = v)),
            const SizedBox(height: GitakoSpacing.md),
            DropdownButtonFormField<String>(
              value: _itemId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Item'),
              items: [
                for (final i in items)
                  DropdownMenuItem(value: i.id, child: Text(i.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _itemId = v),
            ),
            const SizedBox(height: GitakoSpacing.md),
            DropdownButtonFormField<String>(
              value: _storeId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: isTransfer ? 'From store' : 'Store',
              ),
              items: [
                for (final s in stores)
                  DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _storeId = v),
            ),
            if (isTransfer) ...[
              const SizedBox(height: GitakoSpacing.md),
              DropdownButtonFormField<String>(
                value: _destStoreId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'To store'),
                items: [
                  for (final s in stores.where((s) => s.id != _storeId))
                    DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _destStoreId = v),
              ),
            ],
            const SizedBox(height: GitakoSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qty,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      suffixText: items.firstWhere(
                        (i) => i.id == _itemId,
                        orElse: () => _placeholderItem(),
                      ).unit,
                    ),
                  ),
                ),
                if (isReceiptish) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _cost,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                      decoration: const InputDecoration(
                        labelText: 'Unit cost',
                        prefixText: '₦',
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: GitakoSpacing.md),
            TextField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
              ),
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
                    : const Text('Record', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
          ],
        ),
      ),
    );
  }

  InventoryItem _placeholderItem() => InventoryItem(
        id: '', tenantId: '', farmId: '',
        name: '', category: 'other', unit: '',
        valuationMethod: 'weighted_avg', reorderLevel: 0, sku: '',
        onHand: 0, valueKobo: 0,
        updatedAt: '', clientSeq: 0,
      );
}

class _OpToggle extends StatelessWidget {
  const _OpToggle({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  static const _ops = [
    ('receipt', 'Receipt', Icons.arrow_downward),
    ('issue', 'Issue', Icons.arrow_upward),
    ('transfer', 'Transfer', Icons.compare_arrows),
    ('adjustment', 'Adjust', Icons.tune),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: GitakoColors.surfaceMuted,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        children: [
          for (final (code, label, icon) in _ops)
            Expanded(
              child: Material(
                color: value == code ? GitakoColors.brandDeep : Colors.transparent,
                borderRadius: BorderRadius.circular(40),
                child: InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: () => onChanged(code),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 14,
                            color: value == code ? Colors.white : GitakoColors.textPrimary),
                        const SizedBox(width: 4),
                        Text(label,
                            style: TextStyle(
                              color: value == code ? Colors.white : GitakoColors.textPrimary,
                              fontWeight: FontWeight.w600, fontSize: 12,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
