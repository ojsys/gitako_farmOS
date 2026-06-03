import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../auth/active_tenant.dart';
import 'add_enterprise_sheet.dart';
import 'enterprise_card.dart';

/// "My Enterprises" — every enterprise on the farm, grouped into Crops and
/// Livestock, each card showing live metrics and drilling into its detail.
class EnterpriseListScreen extends ConsumerWidget {
  const EnterpriseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    if (farm == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final enterprisesAsync = ref.watch(enterprisesByFarmProvider(farm.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Enterprises', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: GitakoColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business_outlined, color: GitakoColors.brandDeep),
            onPressed: () => AddEnterpriseSheet.show(context),
            tooltip: 'Add Enterprise',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: enterprisesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) return _empty(context);
          final crops = list.where((e) => e.type == 'crop_cycle').toList();
          final livestock = list.where((e) => e.type != 'crop_cycle').toList();

          return ListView(
            padding: const EdgeInsets.all(GitakoSpacing.lg),
            children: [
              _Overview(total: list.length, crops: crops.length, livestock: livestock.length),
              const SizedBox(height: GitakoSpacing.lg),
              if (crops.isNotEmpty) ...[
                _SectionHeader(label: 'Crops', count: crops.length),
                const SizedBox(height: GitakoSpacing.sm),
                for (final e in crops) ...[
                  _cardFor(context, ref, e),
                  const SizedBox(height: GitakoSpacing.sm),
                ],
                const SizedBox(height: GitakoSpacing.md),
              ],
              if (livestock.isNotEmpty) ...[
                _SectionHeader(label: 'Livestock & other', count: livestock.length),
                const SizedBox(height: GitakoSpacing.sm),
                for (final e in livestock) ...[
                  _cardFor(context, ref, e),
                  const SizedBox(height: GitakoSpacing.sm),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _cardFor(BuildContext context, WidgetRef ref, Enterprise e) {
    return EnterpriseCard(
      enterprise: e,
      showActions: true,
      onDelete: () => _confirmDelete(context, ref, e),
    );
  }

  Widget _empty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.layers_outlined, size: 48, color: GitakoColors.textSecondary),
          const SizedBox(height: GitakoSpacing.md),
          const Text('No enterprises added yet.',
              style: TextStyle(color: GitakoColors.textSecondary)),
          const SizedBox(height: GitakoSpacing.lg),
          ElevatedButton.icon(
            onPressed: () => AddEnterpriseSheet.show(context),
            icon: const Icon(Icons.add),
            label: const Text('Add your first enterprise'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Enterprise enterprise) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Enterprise?'),
        content: Text('Are you sure you want to delete "${enterprise.name}"? '
            'This will remove all associated tasks and records.'),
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
      await ref.read(enterpriseRepositoryProvider).deleteEnterprise(enterprise.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted ${enterprise.name}')),
        );
      }
    }
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.total, required this.crops, required this.livestock});
  final int total;
  final int crops;
  final int livestock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        color: GitakoColors.brandSoft,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Row(
        children: [
          _stat('$total', total == 1 ? 'enterprise' : 'enterprises'),
          _divider(),
          _stat('$crops', 'crops'),
          _divider(),
          _stat('$livestock', 'livestock'),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) => Expanded(
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w700, color: GitakoColors.brandDeep)),
            Text(label, style: const TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
          ],
        ),
      );

  Widget _divider() =>
      Container(width: 1, height: 28, color: GitakoColors.brandDeep.withValues(alpha: 0.12));
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.count});
  final String label;
  final int count;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(width: 6),
        Text('$count', style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 14)),
      ],
    );
  }
}
