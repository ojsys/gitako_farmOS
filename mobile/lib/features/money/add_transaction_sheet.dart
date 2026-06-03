import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/repositories/finance_repository.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({super.key, required this.farmId, this.existing});
  final String farmId;

  /// When set, the sheet edits this transaction instead of adding a new one.
  final Transaction? existing;

  static Future<void> show(BuildContext context,
      {required String farmId, Transaction? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GitakoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: AddTransactionSheet(farmId: farmId, existing: existing),
      ),
    );
  }

  @override
  ConsumerState<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  String _kind = 'expense';
  String? _accountId;
  String? _enterpriseId;
  final _amount = TextEditingController();
  final _desc = TextEditingController();
  bool _busy = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _kind = e.kind;
      _accountId = e.accountId;
      _enterpriseId = e.enterpriseId;
      final amt = e.amountKobo.abs() / 100;
      _amount.text = amt == amt.roundToDouble() ? amt.toStringAsFixed(0) : amt.toString();
      _desc.text = e.description;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amt = double.tryParse(_amount.text);
    if (_accountId == null || amt == null || amt <= 0) return;
    setState(() => _busy = true);
    try {
      final enterprises = ref.read(enterprisesByFarmProvider(widget.farmId))
          .asData?.value ?? const [];
      final entName = _enterpriseId == null
          ? null
          : enterprises.firstWhere(
              (e) => e.id == _enterpriseId,
              orElse: () => enterprises.first,
            ).name;
      final repo = ref.read(financeRepositoryProvider);
      if (_isEdit) {
        await repo.updateTransaction(
          current: widget.existing!,
          accountId: _accountId!,
          kind: _kind,
          amountKobo: (amt * 100).round(),
          enterpriseId: _enterpriseId,
          enterpriseName: entName,
          description: _desc.text.trim(),
        );
      } else {
        await repo.recordTransaction(
          tenantId: widget.farmId,
          farmId: widget.farmId,
          accountId: _accountId!,
          kind: _kind,
          amountKobo: (amt * 100).round(),
          enterpriseId: _enterpriseId,
          enterpriseName: entName,
          description: _desc.text.trim(),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Couldn’t save: $e')),
        );
      }
      return;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsByFarmProvider(widget.farmId)).asData?.value ?? const [];
    final enterprises = ref.watch(enterprisesByFarmProvider(widget.farmId))
        .asData?.value ?? const [];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_isEdit ? 'Edit transaction' : 'Add transaction',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            if (_isEdit) ...[
              const SizedBox(height: 2),
              Text(
                'Correction ${widget.existing!.editCount + 1} of ${FinanceRepository.maxEdits}'
                ' — ${FinanceRepository.maxEdits - widget.existing!.editCount - 1} left after this.',
                style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
              ),
            ],
            const SizedBox(height: GitakoSpacing.md),
            _KindToggle(value: _kind, onChange: (v) => setState(() => _kind = v)),
            const SizedBox(height: GitakoSpacing.md),
            DropdownButtonFormField<String>(
              value: _accountId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Account'),
              items: [
                for (final a in accounts)
                  DropdownMenuItem(value: a.id,
                      child: Text(a.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _accountId = v),
            ),
            const SizedBox(height: GitakoSpacing.md),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₦ ',
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
            DropdownButtonFormField<String?>(
              value: _enterpriseId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Tie to enterprise (optional)',
              ),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('— None —')),
                for (final e in enterprises)
                  DropdownMenuItem<String?>(
                    value: e.id, child: Text(e.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _enterpriseId = v),
            ),
            const SizedBox(height: GitakoSpacing.md),
            TextField(
              controller: _desc,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Sold 12 bags maize, bought NPK…',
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
                    : Text(
                        _isEdit
                            ? 'Save changes'
                            : _kind == 'income' ? 'Record income' :
                              _kind == 'expense' ? 'Record expense' : 'Record transfer',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: GitakoSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _KindToggle extends StatelessWidget {
  const _KindToggle({required this.value, required this.onChange});
  final String value;
  final ValueChanged<String> onChange;

  static const _kinds = [
    ('expense', 'Expense', Icons.arrow_upward),
    ('income', 'Income', Icons.arrow_downward),
    ('transfer', 'Transfer', Icons.compare_arrows),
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
          for (final (code, label, icon) in _kinds)
            Expanded(
              child: Material(
                color: value == code ? GitakoColors.brandDeep : Colors.transparent,
                borderRadius: BorderRadius.circular(40),
                child: InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: () => onChange(code),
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
