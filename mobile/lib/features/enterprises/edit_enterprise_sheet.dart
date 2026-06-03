import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/sync/sync_engine.dart';

/// Bottom sheet to edit an existing enterprise.
class EditEnterpriseSheet extends ConsumerStatefulWidget {
  const EditEnterpriseSheet({super.key, required this.enterprise});
  final Enterprise enterprise;

  static Future<void> show(BuildContext context, Enterprise enterprise) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditEnterpriseSheet(enterprise: enterprise),
    );
  }

  @override
  ConsumerState<EditEnterpriseSheet> createState() => _EditEnterpriseSheetState();
}

class _EditEnterpriseSheetState extends ConsumerState<EditEnterpriseSheet> {
  late TextEditingController _nameController;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.enterprise.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: GitakoColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(GitakoRadius.lg)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + GitakoSpacing.xl,
        top: GitakoSpacing.lg,
        left: GitakoSpacing.lg,
        right: GitakoSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Edit Enterprise',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          const Text('Update the name of your enterprise.',
              style: TextStyle(color: GitakoColors.textSecondary)),
          const SizedBox(height: GitakoSpacing.lg),
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Enterprise Name',
              border: OutlineInputBorder(),
              hintText: 'e.g. My Maize Farm',
            ),
          ),
          const SizedBox(height: GitakoSpacing.xl),
          ElevatedButton(
            onPressed: _busy || _nameController.text.trim().isEmpty
                ? null
                : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: GitakoColors.brandDeep,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GitakoRadius.md)),
            ),
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _busy = true);

    try {
      final entRepo = ref.read(enterpriseRepositoryProvider);
      final sync = ref.read(syncEngineProvider);

      await entRepo.updateEnterprise(
        id: widget.enterprise.id,
        name: name,
      );

      unawaited(sync.requestSync());
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated "${widget.enterprise.name}" to "$name"')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: GitakoColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
