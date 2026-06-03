import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../auth/active_tenant.dart';
import 'record_state.dart';

/// Shown when the user has more than one enterprise. Lets them pick which one
/// the activity is being recorded against. Auto-selects when there's exactly one.
class EnterprisePicker extends ConsumerWidget {
  const EnterprisePicker({super.key, this.onSelected});

  final void Function(Enterprise enterprise)? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;
    if (farm == null) {
      return const SizedBox.shrink();
    }
    final entsAsync = ref.watch(enterprisesByFarmProvider(farm.id));
    return entsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => Text('$e'),
      data: (ents) {
        if (ents.isEmpty) return const SizedBox.shrink();

        // Auto-select if nothing is set yet, regardless of count. Otherwise
        // a user with multiple enterprises sees the chip show "Maize" but
        // never actually writes it to state — the submit fails with
        // "Missing farm or activity type".
        final currentId = ref.watch(recordControllerProvider).enterpriseId;
        if (currentId == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final picked = ents.first;
            ref.read(recordControllerProvider.notifier).setEnterprise(
                  id: picked.id, name: picked.name, kind: picked.type,
                );
            onSelected?.call(picked);
          });
        }

        if (ents.length == 1) {
          return _Chip(name: ents.first.name);
        }
        // Multiple: show a popup-menu chip.
        final selectedId = ref.watch(recordControllerProvider).enterpriseId;
        final selected = ents.firstWhere(
          (e) => e.id == selectedId,
          orElse: () => ents.first,
        );
        return _Chip(
          name: selected.name,
          onTap: () async {
            final picked = await showModalBottomSheet<Enterprise>(
              context: context,
              backgroundColor: GitakoColors.background,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (_) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(GitakoSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Which enterprise?',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: GitakoSpacing.md),
                      for (final e in ents)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            e.type == 'crop_cycle' ? Icons.grass : Icons.egg_outlined,
                            color: e.type == 'crop_cycle' ? GitakoColors.brandDeep : const Color(0xFF624A2F),
                          ),
                          title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(e.type == 'crop_cycle' ? 'Crop' : 'Poultry',
                              style: const TextStyle(color: GitakoColors.textSecondary)),
                          onTap: () => Navigator.of(context).pop(e),
                        ),
                    ],
                  ),
                ),
              ),
            );
            if (picked != null) {
              ref.read(recordControllerProvider.notifier).setEnterprise(
                    id: picked.id, name: picked.name, kind: picked.type,
                  );
              onSelected?.call(picked);
            }
          },
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.name, this.onTap});
  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEFE9FA),
      borderRadius: BorderRadius.circular(40),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(40),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.egg_outlined, color: Color(0xFF6B47BC), size: 14),
              const SizedBox(width: 4),
              Text(name,
                  style: const TextStyle(
                    color: Color(0xFF6B47BC), fontSize: 12, fontWeight: FontWeight.w600,
                  )),
              if (onTap != null) const SizedBox(width: 4),
              if (onTap != null) const Icon(Icons.expand_more, size: 14, color: Color(0xFF6B47BC)),
            ],
          ),
        ),
      ),
    );
  }
}
