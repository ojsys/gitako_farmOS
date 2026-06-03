import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/repositories/party_repository.dart';
import '../auth/active_tenant.dart';

class PartiesScreen extends ConsumerWidget {
  const PartiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    if (farm == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final partiesAsync = ref.watch(farmPartiesProvider(farm.id));

    return Scaffold(
      backgroundColor: GitakoColors.background,
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: const Text('Extension Office / Vet', 
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          IconButton(
            onPressed: () => _showPartyDialog(context, ref, farm.id),
            icon: const Icon(Icons.add, color: GitakoColors.brandDeep),
          ),
        ],
      ),
      body: partiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (parties) {
          if (parties.isEmpty) {
            return _EmptyState(onAdd: () => _showPartyDialog(context, ref, farm.id));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(GitakoSpacing.lg),
            itemCount: parties.length,
            separatorBuilder: (_, __) => const SizedBox(height: GitakoSpacing.md),
            itemBuilder: (ctx, i) => _PartyCard(
              party: parties[i],
              onEdit: () => _showPartyDialog(context, ref, farm.id, party: parties[i]),
              onDelete: () => _confirmDelete(context, ref, parties[i], farm.id),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showPartyDialog(BuildContext context, WidgetRef ref, String farmId, {Party? party}) async {
    final nameController = TextEditingController(text: party?.name);
    final phoneController = TextEditingController(text: party?.phone ?? '');
    String kind = party?.kind ?? 'officer';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(party == null ? 'Add External Party' : 'Edit External Party'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Dr. Tunde'),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: kind,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'officer', child: Text('Extension Officer')),
                    DropdownMenuItem(value: 'vet', child: Text('Veterinary Surgeon')),
                    DropdownMenuItem(value: 'supplier', child: Text('Supplier')),
                    DropdownMenuItem(value: 'buyer', child: Text('Buyer')),
                  ],
                  onChanged: (v) => setState(() => kind = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(party == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      final repo = ref.read(partyRepositoryProvider);
      try {
        if (party == null) {
          await repo.create(
            name: nameController.text.trim(),
            kind: kind,
            phone: phoneController.text.trim(),
          );
        } else {
          await repo.update(
            partyId: party.id,
            name: nameController.text.trim(),
            kind: kind,
            phone: phoneController.text.trim(),
          );
        }
        ref.invalidate(farmPartiesProvider(farmId));
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Couldn’t save: $e')),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Party party, String farmId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Party?'),
        content: Text('Are you sure you want to remove ${party.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: GitakoColors.danger),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(partyRepositoryProvider).delete(party.id);
        ref.invalidate(farmPartiesProvider(farmId));
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Couldn’t remove: $e')),
          );
        }
      }
    }
  }
}

class _PartyCard extends StatelessWidget {
  const _PartyCard({required this.party, required this.onEdit, required this.onDelete});
  final Party party;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _getColor(party.kind).withValues(alpha: 0.1),
            child: Icon(_getIcon(party.kind), color: _getColor(party.kind)),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(party.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(
                  '${_getLabel(party.kind)}${party.phone.isNotEmpty ? " · ${party.phone}" : ""}',
                  style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 20)),
          IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, size: 20, color: GitakoColors.danger)),
        ],
      ),
    );
  }

  IconData _getIcon(String kind) {
    switch (kind) {
      case 'vet': return Icons.pets;
      case 'officer': return Icons.assignment_ind;
      case 'supplier': return Icons.shopping_cart;
      case 'buyer': return Icons.monetization_on;
      default: return Icons.person;
    }
  }

  Color _getColor(String kind) {
    switch (kind) {
      case 'vet': return Colors.blue;
      case 'officer': return GitakoColors.brandDeep;
      case 'supplier': return Colors.orange;
      case 'buyer': return Colors.green;
      default: return GitakoColors.textSecondary;
    }
  }

  String _getLabel(String kind) {
    switch (kind) {
      case 'vet': return 'Veterinary Surgeon';
      case 'officer': return 'Extension Officer';
      case 'supplier': return 'Supplier';
      case 'buyer': return 'Buyer';
      default: return kind;
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 64, color: GitakoColors.textSecondary),
            const SizedBox(height: GitakoSpacing.md),
            const Text('No external parties yet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const SizedBox(height: GitakoSpacing.sm),
            const Text(
              'Add your extension officers, vets, and regular suppliers here for easy access.',
              textAlign: TextAlign.center,
              style: TextStyle(color: GitakoColors.textSecondary),
            ),
            const SizedBox(height: GitakoSpacing.xl),
            ElevatedButton(onPressed: onAdd, child: const Text('Add First Party')),
          ],
        ),
      ),
    );
  }
}
