import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/inventory_repository.dart';
import '../auth/active_tenant.dart';
import 'record_inputs.dart';
import 'record_state.dart';

/// Renders the per-activity quick-input fields between the voice transcript
/// and the photo tile on the Speak screen.
class ActivityInputsPanel extends ConsumerWidget {
  const ActivityInputsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(recordControllerProvider).activityType;
    final attrs = ref.watch(recordControllerProvider).attrs;
    final fields = inputsFor(type);
    if (fields.isEmpty) return const SizedBox.shrink();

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
              Icon(Icons.tune, size: 14, color: GitakoColors.textSecondary),
              SizedBox(width: 6),
              Text('DETAILS FOR THIS ACTIVITY',
                  style: TextStyle(
                    color: GitakoColors.textSecondary,
                    fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          for (final f in fields) ...[
            _FieldRow(field: f, value: attrs[f.key], onChanged: (v) {
              ref.read(recordControllerProvider.notifier).setAttr(f.key, v);
            }),
            if (f.consumesInventoryCategory != null) ...[
              const SizedBox(height: 6),
              _InventoryPickRow(field: f),
            ],
            const SizedBox(height: GitakoSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _FieldRow extends StatefulWidget {
  const _FieldRow({required this.field, required this.value, required this.onChanged});

  final InputField field;
  final dynamic value;
  final void Function(dynamic) onChanged;

  @override
  State<_FieldRow> createState() => _FieldRowState();
}

class _FieldRowState extends State<_FieldRow> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value?.toString() ?? '');
  }

  @override
  void didUpdateWidget(covariant _FieldRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final asText = widget.value?.toString() ?? '';
    if (_controller.text != asText) {
      // External reset (e.g. activity type changed) — sync controller.
      _controller.text = asText;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  TextInputType _keyboardFor(InputKind k) {
    switch (k) {
      case InputKind.integer:
        return TextInputType.number;
      case InputKind.decimal:
      case InputKind.money:
        return const TextInputType.numberWithOptions(decimal: true);
      case InputKind.text:
        return TextInputType.text;
    }
  }

  List<TextInputFormatter> _formatters(InputKind k) {
    switch (k) {
      case InputKind.integer:
        return [FilteringTextInputFormatter.digitsOnly];
      case InputKind.decimal:
      case InputKind.money:
        return [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))];
      case InputKind.text:
        return const [];
    }
  }

  void _handleChange(String raw) {
    final trimmed = raw.trim();
    dynamic v;
    if (trimmed.isEmpty) {
      v = null;
    } else if (widget.field.kind == InputKind.integer) {
      v = int.tryParse(trimmed);
    } else if (widget.field.kind == InputKind.decimal || widget.field.kind == InputKind.money) {
      v = double.tryParse(trimmed);
    } else {
      v = trimmed;
    }
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.field;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(f.label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                  if (f.required)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text('*', style: TextStyle(color: GitakoColors.danger, fontSize: 13)),
                    ),
                ],
              ),
              if (f.hint != null)
                Text(f.hint!,
                    style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(width: GitakoSpacing.md),
        Expanded(
          flex: 6,
          child: TextField(
            controller: _controller,
            keyboardType: _keyboardFor(f.kind),
            inputFormatters: _formatters(f.kind),
            onChanged: _handleChange,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              suffixText: f.unit,
              suffixStyle: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}

/// "From: Main store · NPK 20-10-10" picker that pairs an inventory item
/// with a numeric quantity field. Tapping opens a bottom sheet of items in
/// the category filter, grouped by store.
class _InventoryPickRow extends ConsumerWidget {
  const _InventoryPickRow({required this.field});
  final InputField field;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pick = ref.watch(recordControllerProvider).inventoryPicks[field.key];
    final hasPick = pick != null;

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: InkWell(
        onTap: () => _openPicker(context, ref),
        borderRadius: BorderRadius.circular(40),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: hasPick ? GitakoColors.brandSoft : GitakoColors.surface,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: hasPick ? GitakoColors.brandDeep : GitakoColors.border,
              style: hasPick ? BorderStyle.solid : BorderStyle.solid,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasPick ? Icons.inventory_2 : Icons.inventory_2_outlined,
                size: 14,
                color: hasPick ? GitakoColors.brandDeep : GitakoColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  hasPick
                      ? 'From ${pick.storeName} · ${pick.itemName}'
                      : 'Issue from inventory (optional)',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: hasPick ? GitakoColors.brandDeep : GitakoColors.textSecondary,
                    fontSize: 12, fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                hasPick ? Icons.expand_more : Icons.chevron_right,
                size: 14,
                color: hasPick ? GitakoColors.brandDeep : GitakoColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context, WidgetRef ref) async {
    final farm = ref.read(activeFarmProvider).asData?.value;
    if (farm == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GitakoColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PickerSheet(field: field, farmId: farm.id),
    );
  }
}

class _PickerSheet extends ConsumerWidget {
  const _PickerSheet({required this.field, required this.farmId});
  final InputField field;
  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = (ref.watch(itemsByFarmProvider(farmId)).asData?.value ?? const [])
        .where((i) => i.category == field.consumesInventoryCategory)
        .toList();
    final stores = ref.watch(storesByFarmProvider(farmId)).asData?.value ?? const [];
    final currentPick = ref.watch(recordControllerProvider).inventoryPicks[field.key];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Issue ${field.label.toLowerCase()} from',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text(
              'Pick the item you used — we will deduct stock automatically.',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: GitakoSpacing.md),
            if (items.isEmpty)
              Container(
                padding: const EdgeInsets.all(GitakoSpacing.md),
                decoration: BoxDecoration(
                  color: GitakoColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(GitakoRadius.md),
                ),
                child: Text(
                  'No ${field.consumesInventoryCategory} items in inventory yet. Add one from Stores first.',
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final item in items)
                      for (final store in stores)
                        _Choice(
                          item: item, store: store,
                          selected: currentPick?.itemId == item.id &&
                              currentPick?.storeId == store.id,
                          onTap: () {
                            ref.read(recordControllerProvider.notifier).setInventoryPick(
                                  field.key,
                                  InventoryPick(
                                    itemId: item.id, itemName: item.name,
                                    itemUnit: item.unit,
                                    storeId: store.id, storeName: store.name,
                                  ),
                                );
                            Navigator.of(context).pop();
                          },
                        ),
                  ],
                ),
              ),
            if (currentPick != null) ...[
              const SizedBox(height: GitakoSpacing.md),
              TextButton.icon(
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Clear selection'),
                style: TextButton.styleFrom(foregroundColor: GitakoColors.danger),
                onPressed: () {
                  ref.read(recordControllerProvider.notifier)
                      .setInventoryPick(field.key, null);
                  Navigator.of(context).pop();
                },
              ),
            ],
            const SizedBox(height: GitakoSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.item, required this.store,
    required this.selected, required this.onTap,
  });
  final InventoryItem item;
  final Store store;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? GitakoColors.brandSoft : GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GitakoRadius.md),
              border: Border.all(
                color: selected ? GitakoColors.brandDeep : GitakoColors.border,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text('${store.name} · ${item.onHand.toStringAsFixed(item.onHand == item.onHand.truncate() ? 0 : 1)} ${item.unit} on hand',
                          style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: GitakoColors.brandDeep),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
