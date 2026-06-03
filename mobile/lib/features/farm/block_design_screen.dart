import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/block_repository.dart';
import '../auth/active_tenant.dart';

class BlockDesignScreen extends ConsumerWidget {
  const BlockDesignScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    if (farm == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final blocksAsync = ref.watch(blocksProvider(farm.id));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Block Design', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          TextButton.icon(
            onPressed: () => _addBlock(context, ref, farm.id),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Block'),
            style: TextButton.styleFrom(foregroundColor: GitakoColors.brandDeep),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(blocksProvider(farm.id).future),
        child: blocksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (blocks) {
            final totalArea = blocks.fold(0.0, (sum, b) => sum + b.areaHa);
            
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(GitakoSpacing.lg),
              children: [
                if (blocks.isEmpty)
                  _EmptyState(onAdd: () => _addBlock(context, ref, farm.id))
                else ...[
                  _VisualMap(blocks: blocks),
                  const SizedBox(height: GitakoSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Stat(label: 'TOTAL', value: '${totalArea.toStringAsFixed(1)} ha', sub: '${blocks.length} blocks'),
                      _Stat(label: 'USABLE', value: '${(totalArea * 0.9).toStringAsFixed(2)} ha', sub: 'Est. 90%'),
                      _Stat(label: 'PLANT POP.', value: '—', sub: 'Set crop'),
                      _Stat(label: 'EXPECTED', value: '—', sub: 'Set crop'),
                    ],
                  ),
                  const SizedBox(height: GitakoSpacing.lg),
                  for (final b in blocks) ...[
                    _BlockRow(block: b, onDelete: () => _deleteBlock(context, ref, b)),
                    const SizedBox(height: GitakoSpacing.sm),
                  ],
                  const SizedBox(height: GitakoSpacing.xl),
                  const Text('Per-block planting', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: GitakoSpacing.md),
                  const _DataRow(label: 'Ridges', value: '—'),
                  const _DataRow(label: 'Spacing', value: '—'),
                  const _DataRow(label: 'Plants per hole', value: '—'),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _addBlock(BuildContext context, WidgetRef ref, String farmId) async {
    final nameController = TextEditingController();
    final areaController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Block'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Block Name (e.g. Block A1)')),
            TextField(controller: areaController, decoration: const InputDecoration(labelText: 'Area (ha)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );

    if (confirmed == true && nameController.text.isNotEmpty) {
      await ref.read(blockRepositoryProvider).createBlock(
        tenantId: farmId,
        farmId: farmId,
        name: nameController.text,
        areaHa: double.tryParse(areaController.text) ?? 0.0,
      );
    }
  }

  Future<void> _deleteBlock(BuildContext context, WidgetRef ref, FarmBlock block) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Block?'),
        content: Text('Are you sure you want to delete ${block.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: GitakoColors.danger),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(blockRepositoryProvider).deleteBlock(block.id);
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 60),
          const Icon(Icons.map_outlined, size: 64, color: GitakoColors.textSecondary),
          const SizedBox(height: GitakoSpacing.md),
          const Text('No blocks designed yet', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const Text('Divide your farm into blocks to manage planting.', style: TextStyle(color: GitakoColors.textSecondary)),
          const SizedBox(height: GitakoSpacing.lg),
          ElevatedButton(onPressed: onAdd, child: const Text('Add First Block')),
        ],
      ),
    );
  }
}

class _VisualMap extends StatelessWidget {
  const _VisualMap({required this.blocks});
  final List<FarmBlock> blocks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final b in blocks)
            Container(
              width: (MediaQuery.of(context).size.width - 64) / 2,
              height: 100,
              padding: const EdgeInsets.all(GitakoSpacing.sm),
              decoration: BoxDecoration(
                color: b.status == 'urgent' ? const Color(0xFFFFEBEE) : const Color(0xFFC8E6C9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: (b.status == 'urgent' ? Colors.red : GitakoColors.brandDeep).withValues(alpha: 0.3)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(b.name, style: TextStyle(fontWeight: FontWeight.w700, color: b.status == 'urgent' ? Colors.red : GitakoColors.brandDeep, fontSize: 12)),
                    Text('${b.areaHa} ha', style: TextStyle(color: (b.status == 'urgent' ? Colors.red : GitakoColors.brandDeep).withValues(alpha: 0.7), fontSize: 10)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.sub});
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 10, letterSpacing: 0.5)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        Text(sub, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 10)),
      ],
    );
  }
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({required this.block, required this.onDelete});
  final FarmBlock block;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusColor = block.status == 'urgent' ? GitakoColors.danger : block.status == 'check' ? GitakoColors.warning : GitakoColors.success;
    
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.layers_outlined, color: statusColor, size: 18),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(block.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text('${block.areaHa} ha · ${block.cropType ?? "No crop"}', style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.delete_outline, size: 20, color: GitakoColors.textSecondary), onPressed: onDelete),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Text(block.status.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.label, required this.value, this.isDim = false});
  final String label;
  final String value;
  final bool isDim;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isDim ? GitakoColors.textSecondary : GitakoColors.textPrimary, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        ],
      ),
    );
  }
}

