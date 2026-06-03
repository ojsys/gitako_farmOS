import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/repositories/activity_repository.dart';
import '../auth/active_tenant.dart';

/// All logged activities for the active farm, grouped by day.
/// Used as the "Records" bottom-nav destination.
class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(activeFarmProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('Records', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: farm == null
          ? const Center(child: Text('Set up a farm first'))
          : _Body(farmId: farm.id),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.farmId});
  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farmAct = ref.watch(activityRepositoryProvider).watchByFarm(farmId);
    return StreamBuilder<List<ActivityWithEnterprise>>(
      stream: farmAct,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(GitakoSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.book_outlined, color: GitakoColors.textSecondary, size: 48),
                  const SizedBox(height: GitakoSpacing.md),
                  const Text('No records yet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text('Logged activities will appear here.',
                      style: TextStyle(color: GitakoColors.textSecondary)),
                  const SizedBox(height: GitakoSpacing.lg),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Record an activity'),
                    onPressed: () => context.push('/record/pick'),
                  ),
                ],
              ),
            ),
          );
        }
        final grouped = _groupByDay(items);
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, GitakoSpacing.xl),
          itemCount: grouped.length,
          itemBuilder: (_, i) {
            final entry = grouped[i];
            return Padding(
              padding: const EdgeInsets.only(top: GitakoSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.label.toUpperCase(),
                      style: const TextStyle(
                        color: GitakoColors.textSecondary,
                        fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(height: GitakoSpacing.sm),
                  for (final item in entry.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
                      child: _RecordRow(item: item),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<_DayGroup> _groupByDay(List<ActivityWithEnterprise> items) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final groups = <DateTime, List<ActivityWithEnterprise>>{};
    for (final item in items) {
      final at = DateTime.tryParse(item.activity.occurredAt)?.toLocal();
      if (at == null) continue;
      final dayKey = DateTime(at.year, at.month, at.day);
      groups.putIfAbsent(dayKey, () => []).add(item);
    }
    final sortedKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final key in sortedKeys)
        _DayGroup(label: _labelFor(key, start), items: groups[key]!),
    ];
  }

  String _labelFor(DateTime day, DateTime today) {
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today · ${DateFormat('EEE, MMM d').format(day)}';
    if (diff == 1) return 'Yesterday · ${DateFormat('EEE, MMM d').format(day)}';
    if (diff < 7) return DateFormat('EEEE, MMM d').format(day);
    return DateFormat('EEE, MMM d, y').format(day);
  }
}

class _DayGroup {
  _DayGroup({required this.label, required this.items});
  final String label;
  final List<ActivityWithEnterprise> items;
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.item});
  final ActivityWithEnterprise item;

  @override
  Widget build(BuildContext context) {
    final time = DateTime.tryParse(item.activity.occurredAt)?.toLocal();
    final timeLabel = time == null ? '' : DateFormat('HH:mm').format(time);
    final approved = item.activity.approvedAt != null;
    final photoKeys = _decodePhotoKeys(item.activity.photoKeysJson);

    return Material(
      color: GitakoColors.surface,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        onTap: () => _showDetail(context, item),
        child: Container(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Row(
            children: [
              _Thumb(path: photoKeys.isEmpty ? null : photoKeys.first),
              const SizedBox(width: GitakoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_humanize(item.activity.type)} · ${item.enterprise.name}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.activity.notes.isNotEmpty)
                      Text(item.activity.notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(timeLabel,
                            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
                        if (item.activity.costKobo > 0) ...[
                          const SizedBox(width: 8),
                          Text('₦${(item.activity.costKobo / 100).toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: GitakoColors.textSecondary, fontSize: 11,
                              )),
                        ],
                        const Spacer(),
                        _StatusChip(approved: approved),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _humanize(String type) {
    return type
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static List<String> _decodePhotoKeys(String raw) {
    if (raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return const [];
    }
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({this.path});
  final String? path;
  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 48, height: 48,
      decoration: BoxDecoration(
        color: GitakoColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.eco, color: GitakoColors.textSecondary, size: 22),
    );
    if (path == null) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 48, height: 48,
        child: Image(
          image: FileImage(File(path!)),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.approved});
  final bool approved;
  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = approved
        ? ('Approved', GitakoColors.brandSoft, GitakoColors.brandDeep)
        : ('Pending', const Color(0xFFFBEFD7), GitakoColors.warning);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(40)),
      child: Text(label,
          style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}

void _showDetail(BuildContext context, ActivityWithEnterprise item) {
  final time = DateTime.tryParse(item.activity.occurredAt)?.toLocal();
  final timeLabel = time == null ? '' : DateFormat('EEE, MMM d · HH:mm').format(time);
  final attrs = _decodeAttrs(item.activity.attrsJson);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: GitakoColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${_RecordRow._humanize(item.activity.type)} · ${item.enterprise.name}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(timeLabel, style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
            const SizedBox(height: GitakoSpacing.md),
            if (item.activity.notes.isNotEmpty) ...[
              Text(item.activity.notes, style: const TextStyle(fontSize: 14, height: 1.4)),
              const SizedBox(height: GitakoSpacing.md),
            ],
            if (attrs.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 8),
              for (final entry in attrs.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 130,
                        child: Text(
                          entry.key.replaceAll('_', ' ').toUpperCase(),
                          style: const TextStyle(
                            color: GitakoColors.textSecondary,
                            fontSize: 11, letterSpacing: 0.6, fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text('${entry.value}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],
            if (item.activity.costKobo > 0) ...[
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('TOTAL COST',
                      style: TextStyle(
                        color: GitakoColors.textSecondary,
                        fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
                      )),
                  const Spacer(),
                  Text('₦${(item.activity.costKobo / 100).toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
            const SizedBox(height: GitakoSpacing.md),
            Row(
              children: [
                if (item.activity.gpsLat != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: GitakoColors.surface,
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(color: GitakoColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 12, color: GitakoColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          '${item.activity.gpsLat!.toStringAsFixed(3)}, ${item.activity.gpsLng!.toStringAsFixed(3)}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: GitakoSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push('/enterprises/${item.enterprise.id}');
                },
                icon: const Icon(Icons.insights_outlined, size: 16),
                label: Text('Open ${item.enterprise.name}'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Map<String, dynamic> _decodeAttrs(String raw) {
  if (raw.isEmpty) return const {};
  try {
    return (jsonDecode(raw) as Map).cast<String, dynamic>();
  } catch (_) {
    return const {};
  }
}
