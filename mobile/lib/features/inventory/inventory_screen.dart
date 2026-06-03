import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/inventory_repository.dart';
import '../auth/active_tenant.dart';
import 'add_item_sheet.dart';
import 'add_movement_sheet.dart';

/// "Stores" tab — matches /screens_download/mobile_money_inventory/Stores _ inventory.png.
/// KPI strip (Items / Value / Low stock) · store filter pills · items grouped
/// by category · recent movements list.
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  /// null = "All stores", otherwise the store id.
  String? _selectedStoreId;

  @override
  Widget build(BuildContext context) {
    final farmAsync = ref.watch(activeFarmProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('Stores',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add item'),
              style: TextButton.styleFrom(
                foregroundColor: GitakoColors.brandDeep,
                backgroundColor: GitakoColors.brandSoft,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              ),
              onPressed: () {
                final farm = ref.read(activeFarmProvider).asData?.value;
                if (farm != null) {
                  AddItemSheet.show(context, farmId: farm.id);
                }
              },
            ),
          ),
        ],
      ),
      body: farmAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (farm) {
          if (farm == null) return const Center(child: Text('No farm yet.'));
          return _Body(
            farmId: farm.id,
            selectedStoreId: _selectedStoreId,
            onSelectStore: (id) => setState(() => _selectedStoreId = id),
          );
        },
      ),
      floatingActionButton: farmAsync.asData?.value != null
          ? FloatingActionButton.extended(
              backgroundColor: GitakoColors.brandDeep,
              icon: const Icon(Icons.compare_arrows, color: Colors.white),
              label: const Text('Record movement',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              onPressed: () {
                final farm = ref.read(activeFarmProvider).asData?.value;
                if (farm != null) {
                  AddMovementSheet.show(context, farmId: farm.id);
                }
              },
            )
          : null,
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.farmId,
    required this.selectedStoreId,
    required this.onSelectStore,
  });

  final String farmId;
  final String? selectedStoreId;
  final ValueChanged<String?> onSelectStore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(storesByFarmProvider(farmId)).asData?.value ?? const [];
    final items = ref.watch(itemsByFarmProvider(farmId)).asData?.value ?? const [];
    final movements = ref.watch(recentMovementsProvider(farmId)).asData?.value ?? const [];

    // Build stock-on-hand + value from the cached snapshots on each item.
    final totalValue = items.fold<int>(0, (sum, i) => sum + i.valueKobo);
    final lowStock = items.where((i) => i.onHand < i.reorderLevel).length;

    // Filter items by store if a store is selected. We need movements to
    // determine which items have stock in the picked store; a missing
    // movement means 0 stock there. Use a Set lookup.
    final filteredItems = selectedStoreId == null
        ? items
        : items.where((item) {
            final has = movements.any(
              (m) => m.itemId == item.id && m.storeId == selectedStoreId,
            );
            return has;
          }).toList();

    final byCategory = <String, List<InventoryItem>>{};
    for (final item in filteredItems) {
      byCategory.putIfAbsent(item.category, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, 100),
      children: [
        const SizedBox(height: GitakoSpacing.sm),
        Row(
          children: [
            Expanded(child: _Kpi(label: 'ITEMS', value: '${items.length}',
                hint: 'across ${stores.length} ${stores.length == 1 ? 'store' : 'stores'}')),
            const SizedBox(width: 8),
            Expanded(child: _Kpi(label: 'VALUE',
                value: '₦${_compact(totalValue / 100)}', hint: 'weighted avg')),
            const SizedBox(width: 8),
            Expanded(child: _Kpi(
              label: 'LOW STOCK', value: '$lowStock',
              hint: lowStock > 0 ? 'reorder soon' : 'all good',
              tone: lowStock > 0 ? _KpiTone.warning : _KpiTone.neutral,
            )),
          ],
        ),
        const SizedBox(height: GitakoSpacing.lg),
        _StoreChips(
          stores: stores,
          selectedStoreId: selectedStoreId,
          onSelect: onSelectStore,
          onAddStore: () => _showAddStoreDialog(context, ref, farmId),
        ),
        const SizedBox(height: GitakoSpacing.lg),
        if (items.isEmpty)
          _EmptyState(
            onAddItem: () => AddItemSheet.show(context, farmId: farmId),
            onAddStore: () => _showAddStoreDialog(context, ref, farmId),
            hasStores: stores.isNotEmpty,
          )
        else
          for (final category in byCategory.keys) ...[
            Padding(
              padding: const EdgeInsets.only(top: GitakoSpacing.md, bottom: 6),
              child: Text(
                _categoryLabel(category).toUpperCase(),
                style: const TextStyle(
                  color: GitakoColors.textSecondary,
                  fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final item in byCategory[category]!)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _ItemRow(item: item),
              ),
          ],
        const SizedBox(height: GitakoSpacing.lg),
        if (movements.isNotEmpty) ...[
          const Text(
            'Recent movements',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: GitakoSpacing.sm),
          for (final m in movements.take(8))
            _MovementRow(movement: m, items: items, stores: stores),
        ],
      ],
    );
  }

  static String _categoryLabel(String code) {
    switch (code) {
      case 'seed': return 'Seed';
      case 'fertilizer': return 'Fertilizer';
      case 'pesticide': return 'Pesticide';
      case 'feed': return 'Feed';
      case 'vet': return 'Vet supplies';
      case 'produce': return 'Produce';
      case 'livestock': return 'Livestock';
      case 'processed': return 'Processed';
      case 'supplies': return 'Supplies';
    }
    return 'Other';
  }

  static String _compact(double n) {
    if (n.abs() >= 1_000_000) return '${(n / 1_000_000).toStringAsFixed(1)}m';
    if (n.abs() >= 1_000) return '${(n / 1_000).toStringAsFixed(0)}k';
    return n.toStringAsFixed(0);
  }

  Future<void> _showAddStoreDialog(BuildContext context, WidgetRef ref, String farmId) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add a store'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Main store · Seed shed · Feed bunker…',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(inventoryRepositoryProvider).createStore(
            tenantId: farmId, farmId: farmId, name: name,
          );
    }
  }
}

enum _KpiTone { neutral, warning }

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label, required this.value, required this.hint,
    this.tone = _KpiTone.neutral,
  });
  final String label;
  final String value;
  final String hint;
  final _KpiTone tone;

  @override
  Widget build(BuildContext context) {
    final isWarn = tone == _KpiTone.warning;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: isWarn ? const Color(0xFFFBEFD7) : GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: isWarn ? const Color(0xFFE5C68A) : GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                color: GitakoColors.textSecondary,
                fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w700,
                color: isWarn ? const Color(0xFFB8761F) : GitakoColors.textPrimary,
              )),
          Text(hint,
              style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _StoreChips extends StatelessWidget {
  const _StoreChips({
    required this.stores, required this.selectedStoreId,
    required this.onSelect, required this.onAddStore,
  });
  final List<Store> stores;
  final String? selectedStoreId;
  final ValueChanged<String?> onSelect;
  final VoidCallback onAddStore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _Chip(
            label: 'All stores',
            active: selectedStoreId == null,
            onTap: () => onSelect(null),
          ),
          for (final s in stores)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: _Chip(
                label: s.name,
                active: selectedStoreId == s.id,
                onTap: () => onSelect(s.id),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: _Chip(
              label: '+ Add store',
              active: false,
              onTap: onAddStore,
              variant: _ChipVariant.dashed,
            ),
          ),
        ],
      ),
    );
  }
}

enum _ChipVariant { solid, dashed }

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label, required this.active, required this.onTap,
    this.variant = _ChipVariant.solid,
  });
  final String label;
  final bool active;
  final VoidCallback onTap;
  final _ChipVariant variant;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? GitakoColors.brandDeep : GitakoColors.surface,
      borderRadius: BorderRadius.circular(40),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(40),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: active ? GitakoColors.brandDeep : GitakoColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : GitakoColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});
  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final low = item.onHand < item.reorderLevel;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: low ? const Color(0xFFFDF5E5) : GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: low ? const Color(0xFFE5C68A) : GitakoColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: GitakoColors.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.inventory_2_outlined,
                color: GitakoColors.textSecondary, size: 20),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                if (item.valueKobo > 0)
                  Text(
                    '₦${NumberFormat('#,##0').format(item.valueKobo / 100 / (item.onHand == 0 ? 1 : item.onHand))} / ${item.unit}',
                    style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_formatQty(item.onHand)} ${item.unit}',
                style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 14,
                  color: low ? const Color(0xFFB8761F) : GitakoColors.textPrimary,
                ),
              ),
              if (low)
                const Text('Low',
                    style: TextStyle(
                      color: Color(0xFFB8761F),
                      fontSize: 11, fontWeight: FontWeight.w600,
                    )),
            ],
          ),
        ],
      ),
    );
  }

  String _formatQty(double q) {
    if (q == q.truncate()) return q.toStringAsFixed(0);
    return q.toStringAsFixed(1);
  }
}

class _MovementRow extends StatelessWidget {
  const _MovementRow({
    required this.movement, required this.items, required this.stores,
  });
  final InventoryMovement movement;
  final List<InventoryItem> items;
  final List<Store> stores;

  @override
  Widget build(BuildContext context) {
    final item = items.firstWhere(
      (i) => i.id == movement.itemId,
      orElse: () => _placeholderItem(),
    );
    final store = stores.firstWhere(
      (s) => s.id == movement.storeId,
      orElse: () => _placeholderStore(),
    );
    final occurred = DateTime.tryParse(movement.occurredAt)?.toLocal();
    final timeLabel = occurred == null ? '' : DateFormat('MMM d · HH:mm').format(occurred);
    final isNegative = movement.qty < 0;
    final color = isNegative ? const Color(0xFFB23A2B) : const Color(0xFF1F8B4C);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(
            color: color, shape: BoxShape.circle,
          )),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${movement.qty > 0 ? '+' : ''}${movement.qty.toStringAsFixed(movement.qty == movement.qty.truncate() ? 0 : 1)} '
                  '${item.unit} ${item.name}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 13),
                ),
                Text(
                  '${store.name} · ${movement.op}',
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(timeLabel,
              style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  InventoryItem _placeholderItem() => InventoryItem(
        id: movement.itemId, tenantId: movement.tenantId, farmId: '',
        name: 'Unknown item', category: 'other', unit: '',
        valuationMethod: 'weighted_avg', reorderLevel: 0, sku: '',
        onHand: 0, valueKobo: 0,
        updatedAt: '', clientSeq: 0,
      );
  Store _placeholderStore() => Store(
        id: movement.storeId, tenantId: movement.tenantId, farmId: '',
        name: 'Unknown store', locationNote: '',
        updatedAt: '', clientSeq: 0,
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.onAddItem,
    required this.onAddStore,
    required this.hasStores,
  });
  final VoidCallback onAddItem;
  final VoidCallback onAddStore;
  final bool hasStores;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.xl),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.inventory_2_outlined,
              color: GitakoColors.textSecondary, size: 48),
          const SizedBox(height: GitakoSpacing.md),
          const Text('No items yet',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text(
            'Add stores and items first; then record receipts and issues as stock moves.',
            textAlign: TextAlign.center,
            style: TextStyle(color: GitakoColors.textSecondary),
          ),
          const SizedBox(height: GitakoSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!hasStores)
                OutlinedButton.icon(
                  icon: const Icon(Icons.add_business_outlined),
                  label: const Text('Add store'),
                  onPressed: onAddStore,
                ),
              if (!hasStores) const SizedBox(width: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add item'),
                onPressed: hasStores ? onAddItem : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
