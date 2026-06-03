import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/repositories/finance_repository.dart';

class AddAccountSheet extends ConsumerStatefulWidget {
  const AddAccountSheet({super.key, required this.farmId});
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
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: AddAccountSheet(farmId: farmId),
      ),
    );
  }

  @override
  ConsumerState<AddAccountSheet> createState() => _AddAccountSheetState();
}

class _AddAccountSheetState extends ConsumerState<AddAccountSheet> {
  final _name = TextEditingController();
  final _opening = TextEditingController(text: '0');
  String _type = 'cash';
  bool _busy = false;

  static const _types = [
    ('cash', 'Cash on hand'),
    ('bank', 'Bank account'),
    ('momo', 'Mobile money'),
    ('supplier_credit', 'Supplier credit'),
    ('customer_credit', 'Customer credit'),
  ];

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    setState(() => _busy = true);
    try {
      final openingNaira = double.tryParse(_opening.text) ?? 0;
      await ref.read(financeRepositoryProvider).createAccount(
            tenantId: widget.farmId,
            farmId: widget.farmId,
            name: name,
            type: _type,
            openingBalanceKobo: (openingNaira * 100).round(),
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
            const Text('Add account',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: GitakoSpacing.lg),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Account name',
                hintText: 'Cash on hand, Zenith Bank, Opay…',
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
            DropdownButtonFormField<String>(
              value: _type,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Account type'),
              items: [
                for (final (code, label) in _types)
                  DropdownMenuItem(value: code, child: Text(label)),
              ],
              onChanged: (v) => setState(() => _type = v ?? 'cash'),
            ),
            const SizedBox(height: GitakoSpacing.md),
            TextField(
              controller: _opening,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
              decoration: const InputDecoration(
                labelText: 'Opening balance',
                prefixText: '₦ ',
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
                    : const Text('Add account', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
          ],
        ),
      ),
    );
  }
}
