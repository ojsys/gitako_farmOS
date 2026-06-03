import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/remote/api_client.dart';
import '../../data/remote/notifications_api.dart';
import '../../data/remote/season_tasks_api.dart' as api;
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/enterprise_repository.dart';
import '../../data/sync/sync_engine.dart';
import '../auth/active_tenant.dart';
import '../auth/hydrate_controller.dart';
import '../record/record_state.dart' as record;
import '../sync/sync_status_indicator.dart';

class WorkItem {
  WorkItem({
    required this.id,
    required this.label,
    required this.enterpriseName,
    required this.enterpriseType,
    required this.type,
    required this.isDone,
    this.time,
    this.notes = '',
    this.originalTask,
    this.originalActivity,
  });

  final String id;
  final String label;
  final String enterpriseName;
  final String enterpriseType;
  final String type; // e.g. 'weeding', 'planting'
  final bool isDone;
  final DateTime? time;
  final String notes;
  final api.SeasonTask? originalTask;
  final ActivityWithEnterprise? originalActivity;
}

final todayWorkProvider = FutureProvider.family<List<WorkItem>, String>((ref, farmId) async {
  final tasksAsync = await ref.watch(api.seasonTasksForFarmProvider.future);
  final activitiesAsync = await ref.watch(todayActivitiesProvider(farmId).future);
  final enterprises = await ref.watch(enterprisesByFarmProvider(farmId).future);

  final today = DateTime.now();
  final todayYmd = DateTime(today.year, today.month, today.day);

  // 1. Get all tasks due today or overdue
  final items = <WorkItem>[];
  for (final t in tasksAsync) {
    final tDate = DateTime(t.targetDate.year, t.targetDate.month, t.targetDate.day);
    if (tDate.isAtSameMomentAs(todayYmd) || t.isOverdue) {
      final ent = (enterprises).firstWhere(
        (e) => e.id == t.enterpriseId, 
        orElse: () => enterprises.first
      );
      items.add(WorkItem(
        id: t.id,
        label: t.label,
        enterpriseName: ent.name,
        enterpriseType: ent.type,
        type: t.activityType,
        isDone: t.status == 'done',
        time: t.targetDate,
        notes: t.notes,
        originalTask: t,
      ));
    }
  }

  // 2. Add activities logged today that aren't linked to a task (or just add all as fallback)
  // For now, let's just add activities that happened today but aren't matched by the backend yet.
  // Actually, the backend matches them, so they should appear as 'done' tasks.
  // But if a user logs something random, it won't be in the task list.
  for (final a in activitiesAsync) {
    // Simplification: if the activity type and enterprise match a 'done' task today, skip it.
    final matched = items.any((it) => 
      it.isDone && 
      it.type == a.activity.type && 
      it.enterpriseName == a.enterprise.name
    );
    
    if (!matched) {
      items.add(WorkItem(
        id: a.activity.id,
        label: a.activity.type.replaceAll('_', ' '),
        enterpriseName: a.enterprise.name,
        enterpriseType: a.enterprise.type,
        type: a.activity.type,
        isDone: true,
        time: DateTime.tryParse(a.activity.occurredAt),
        notes: a.activity.notes,
        originalActivity: a,
      ));
    }
  }

  return items..sort((a, b) => (a.time ?? today).compareTo(b.time ?? today));
});

/// Home — modeled on /screens_download/mobile_home/Today's Farm Work.png.
/// Pulls greeting, farm name, today's tasks, and quick actions from real state.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(tenantBinderProvider); // keep sync engine tenant in lockstep with active farm
    // Fetch farms from server if local DB is empty (e.g. fresh install after wipe).
    Future.microtask(() => ref.read(hydrateControllerProvider).ensureHydrated());
    // Bounce to auth if the server invalidates our token.
    ref.listen<int>(signedOutSignalProvider, (_, __) {
      if (context.mounted) context.go('/onboarding/auth-choice');
    });
    final farmAsync = ref.watch(activeFarmProvider);
    final conflicts = ref.watch(syncConflictsProvider).asData?.value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gitako',
            style: TextStyle(color: GitakoColors.brand, fontWeight: FontWeight.w700)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: SyncStatusIndicator()),
          ),
          _NotificationBellAction(),
          _CopilotAction(),
          SizedBox(width: 4),
        ],
      ),
      body: farmAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (farm) {
          if (farm == null) return const _NoFarm();
          return _HomeBody(farm: farm, conflicts: conflicts);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: GitakoColors.brandDeep,
        onTap: (i) {
          switch (i) {
            case 0:
              break; // already here
            case 1:
              context.push('/plan');
            case 2:
              context.push('/records');
            case 3:
              context.push('/money');
            case 4:
              context.push('/more');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Today'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Plan'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Records'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Money'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
      // Float the FAB above the bar (not docked into it) so the centre
      // 'Records' nav item stays visible and tappable underneath.
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: GitakoColors.brandDeep,
        onPressed: () => context.push('/record/pick'),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _NoFarm extends StatelessWidget {
  const _NoFarm();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.layers_outlined, color: GitakoColors.textSecondary, size: 48),
            const SizedBox(height: GitakoSpacing.md),
            const Text('No farm yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Set up your farm to start tracking activities.',
                textAlign: TextAlign.center,
                style: TextStyle(color: GitakoColors.textSecondary)),
            const SizedBox(height: GitakoSpacing.lg),
            ElevatedButton(
              onPressed: () => context.go('/onboarding/account-type'),
              child: const Text('Set up farm'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.farm, required this.conflicts});
  final Farm farm;
  final List conflicts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    final regionLine = [farm.region, _seasonLabel()].where((s) => s.isNotEmpty).join(' · ');
    
    final workAsync = ref.watch(todayWorkProvider(farm.id));
    final tasks = workAsync.asData?.value ?? const [];
    final done = tasks.where((t) => t.isDone).length;
    final hasConflicts = conflicts.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, 100),
      children: [
        const SizedBox(height: GitakoSpacing.sm),
        Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: GitakoColors.brandSoft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                _initial(farm.name),
                style: const TextStyle(color: GitakoColors.brandDeep, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: GitakoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting,
                      style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
                  Text(farm.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  if (regionLine.isNotEmpty)
                    Text(regionLine,
                        style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: GitakoSpacing.lg),
        _TodayCard(taskCount: tasks.length, done: done),
        const SizedBox(height: GitakoSpacing.md),
        _QuickActions(),
        const SizedBox(height: GitakoSpacing.md),
        const _WeatherStrip(),
        if (hasConflicts) ...[
          const SizedBox(height: GitakoSpacing.md),
          _ConflictsBanner(count: conflicts.length),
        ],
        const SizedBox(height: GitakoSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Farm Work · ${DateFormat('EEE, MMM d').format(DateTime.now())}",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: GitakoColors.brandSoft,
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Text('Today',
                  style: TextStyle(
                    color: GitakoColors.brandDeep, fontSize: 11, fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        ),
        const SizedBox(height: GitakoSpacing.sm),
        workAsync.when(
          loading: () => const Center(child: Padding(
            padding: EdgeInsets.all(GitakoSpacing.xl),
            child: CircularProgressIndicator(),
          )),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) => _TodayTaskList(tasks: list),
        ),
      ],
    );
  }

  static String _initial(String name) {
    final parts = name.split(' ').where((p) => p.isNotEmpty).take(2).toList();
    if (parts.isEmpty) return '?';
    return parts.first[0].toUpperCase();
  }

  static String _seasonLabel() {
    final m = DateTime.now().month;
    final isWet = m >= 4 && m <= 10;
    return '${DateTime.now().year} ${isWet ? 'Wet' : 'Dry'} Season';
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.taskCount, required this.done});
  final int taskCount;
  final int done;

  @override
  Widget build(BuildContext context) {
    final pct = taskCount == 0 ? 0.0 : done / taskCount;
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        color: GitakoColors.brandDeep,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text("TODAY'S FARM WORK",
                  style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.2)),
              _TodayMoneyChip(),
            ],
          ),
          const SizedBox(height: GitakoSpacing.sm),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.white),
              children: [
                TextSpan(
                  text: '$done',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
                ),
                TextSpan(text: '/$taskCount', style: const TextStyle(fontSize: 20, color: Colors.white70)),
              ],
            ),
          ),
          Text(
            taskCount == 0
                ? 'No tasks yet today · tap + to log activity'
                : '$done done · ${(pct * 100).round()}% complete',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: GitakoSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayMoneyChip extends StatelessWidget {
  const _TodayMoneyChip();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 12),
          SizedBox(width: 4),
          Text('₦0 today', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.95,
      children: [
        _ActionTile(
          icon: Icons.mic,
          accent: const Color(0xFFE9E1F8),
          accentFg: const Color(0xFF6B47BC),
          label: 'Record',
          subLabel: 'Activity',
          onTap: () => context.push('/record/pick'),
        ),
        _ActionTile(
          icon: Icons.receipt_long_outlined,
          accent: const Color(0xFFF6E2C0),
          accentFg: const Color(0xFFA0712F),
          label: 'Add',
          subLabel: 'Expense',
          onTap: () => context.push('/money'),
        ),
        _ActionTile(
          icon: Icons.grass,
          accent: GitakoColors.brandSoft,
          accentFg: GitakoColors.brandDeep,
          label: 'Add',
          subLabel: 'Harvest',
          onTap: () => context.push('/record/pick'),
        ),
        _ActionTile(
          icon: Icons.show_chart,
          accent: const Color(0xFFE8EFE8),
          accentFg: const Color(0xFF1F8B4C),
          label: 'View',
          subLabel: 'Report',
          onTap: () => context.push('/reports'),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.accent,
    required this.accentFg,
    required this.label,
    required this.subLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final Color accentFg;
  final String label;
  final String subLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GitakoColors.surface,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Container(
          padding: const EdgeInsets.all(GitakoSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(GitakoRadius.md),
            border: Border.all(color: GitakoColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accentFg, size: 18),
              ),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(subLabel,
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherStrip extends StatelessWidget {
  const _WeatherStrip();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.md, vertical: GitakoSpacing.sm),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny_outlined, color: Color(0xFFD8A35E)),
          const SizedBox(width: 8),
          const Text('32°', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(width: 6),
          const Text('· partly cloudy',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
          const Spacer(),
          const Text('26 → 33° · Humid 78%',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _ConflictsBanner extends StatelessWidget {
  const _ConflictsBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFBE9E7),
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: InkWell(
        onTap: () => context.push('/sync/conflicts'),
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(GitakoSpacing.md),
          child: Row(
            children: [
              const Icon(Icons.merge_type, color: GitakoColors.danger),
              const SizedBox(width: GitakoSpacing.sm),
              Expanded(
                child: Text(
                  '$count sync conflict${count == 1 ? '' : 's'} need your decision',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.chevron_right, color: GitakoColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tabbed today list: Crops vs Livestock. Default tab follows whichever side
/// has activity today; ties go to Crops. Visible enterprise kind is inferred
/// from each task's enterprise.type (crop_cycle | flock).
class _TodayTaskList extends StatefulWidget {
  const _TodayTaskList({required this.tasks});
  final List<WorkItem> tasks;

  @override
  State<_TodayTaskList> createState() => _TodayTaskListState();
}

class _TodayTaskListState extends State<_TodayTaskList> {
  static const _crops = 'crop_cycle';
  static const _livestock = 'livestock';
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = _defaultKind(widget.tasks);
  }

  @override
  void didUpdateWidget(_TodayTaskList old) {
    super.didUpdateWidget(old);
    if (old.tasks.isEmpty && widget.tasks.isNotEmpty) {
      setState(() => _selected = _defaultKind(widget.tasks));
    }
  }

  static String _defaultKind(List<WorkItem> tasks) {
    final crops = tasks.where((t) => t.enterpriseType == _crops).length;
    final livestock = tasks.where((t) => t.enterpriseType != _crops).length;
    return livestock > crops ? _livestock : _crops;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.tasks.where((t) {
      if (_selected == _crops) return t.enterpriseType == _crops;
      return t.enterpriseType != _crops;
    }).toList();

    final cropsCount = widget.tasks.where((t) => t.enterpriseType == _crops).length;
    final livestockCount = widget.tasks.where((t) => t.enterpriseType != _crops).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _KindSwitcher(
          selected: _selected,
          cropsCount: cropsCount,
          livestockCount: livestockCount,
          onChange: (k) => setState(() => _selected = k),
        ),
        const SizedBox(height: GitakoSpacing.sm),
        if (filtered.isEmpty)
          _EmptyTaskState(kind: _selected)
        else
          for (final t in filtered)
            Padding(
              padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
              child: _TaskRow(item: t),
            ),
      ],
    );
  }
}

class _KindSwitcher extends StatelessWidget {
  const _KindSwitcher({
    required this.selected,
    required this.cropsCount,
    required this.livestockCount,
    required this.onChange,
  });
  final String selected;
  final int cropsCount;
  final int livestockCount;
  final ValueChanged<String> onChange;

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
          _Tab(
            label: 'Crops', icon: Icons.grass, count: cropsCount,
            active: selected == 'crop_cycle',
            onTap: () => onChange('crop_cycle'),
          ),
          _Tab(
            label: 'Livestock', icon: Icons.egg_outlined, count: livestockCount,
            active: selected == 'livestock',
            onTap: () => onChange('livestock'),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label, required this.icon, required this.count,
    required this.active, required this.onTap,
  });
  final String label;
  final IconData icon;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: active ? GitakoColors.brandDeep : Colors.transparent,
        borderRadius: BorderRadius.circular(40),
        child: InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14,
                    color: active ? Colors.white : GitakoColors.textPrimary),
                const SizedBox(width: 6),
                Text(label,
                    style: TextStyle(
                      color: active ? Colors.white : GitakoColors.textPrimary,
                      fontWeight: FontWeight.w700, fontSize: 13,
                    )),
                if (count > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white.withValues(alpha: 0.2)
                          : GitakoColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$count',
                        style: TextStyle(
                          color: active ? Colors.white : GitakoColors.textPrimary,
                          fontSize: 11, fontWeight: FontWeight.w700,
                        )),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyTaskState extends StatelessWidget {
  const _EmptyTaskState({this.kind});
  final String? kind;

  @override
  Widget build(BuildContext context) {
    final isCrops = kind == 'crop_cycle';
    final isLivestock = kind == 'livestock';
    final title = isCrops
        ? 'No crop work today'
        : isLivestock
            ? 'No livestock work today'
            : 'Nothing logged today yet';
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        children: [
          Icon(
            isLivestock ? Icons.egg_outlined : isCrops ? Icons.grass : Icons.task_alt,
            color: GitakoColors.textSecondary, size: 36,
          ),
          const SizedBox(height: GitakoSpacing.sm),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text('Tap + to record what happened.',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.item});
  final WorkItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approved = item.isDone;
    final timeLabel = item.time == null ? '' : DateFormat('HH:mm').format(item.time!);
    
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: InkWell(
        onTap: approved ? null : () => _handleTaskTap(context, ref, item),
        child: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: approved ? GitakoColors.brandDeep : Colors.transparent,
                border: Border.all(
                  color: approved ? GitakoColors.brandDeep : GitakoColors.warning,
                  width: approved ? 0 : 2,
                ),
              ),
              child: approved ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
            ),
            const SizedBox(width: GitakoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.label} — ${item.enterpriseName}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      decoration: approved ? TextDecoration.lineThrough : null,
                      color: approved ? GitakoColors.textSecondary : GitakoColors.textPrimary,
                    ),
                  ),
                  if (item.notes.isNotEmpty)
                    Text(item.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            if (timeLabel.isNotEmpty)
              Text(timeLabel,
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Future<void> _handleTaskTap(BuildContext context, WidgetRef ref, WorkItem item) async {
    if (item.originalTask != null) {
      // It's a planned SeasonTask
      final farm = ref.read(activeFarmProvider).asData?.value;
      if (farm == null) return;
      
      final choice = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: GitakoColors.background,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(GitakoSpacing.lg),
                child: Column(
                  children: [
                    Text(item.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(item.enterpriseName, style: const TextStyle(color: GitakoColors.textSecondary)),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.mic_outlined, color: GitakoColors.brandDeep),
                title: const Text('Record details & complete', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Add notes, photos, or costs'),
                onTap: () => Navigator.pop(ctx, 'record'),
              ),
              ListTile(
                leading: const Icon(Icons.check_circle_outline, color: GitakoColors.success),
                title: const Text('Quick complete', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Mark as done without extra details'),
                onTap: () => Navigator.pop(ctx, 'complete'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
      
      if (choice == 'complete') {
        try {
          await ref.read(api.seasonTasksApiProvider).complete(item.originalTask!.id, farm.id);
          ref.invalidate(api.seasonTasksForFarmProvider);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
          }
        }
      } else if (choice == 'record') {
        // Initialize record state with task context
        final controller = ref.read(record.recordControllerProvider.notifier);
        controller.reset();
        controller.setEnterprise(
          id: item.originalTask!.enterpriseId, 
          name: item.enterpriseName, 
          kind: item.enterpriseType
        );
        controller.setTask(id: item.originalTask!.id, label: item.label);
        
        // Find matching ActivityType enum if possible
        final type = record.ActivityType.values.where(
          (v) => v.code == item.type && v.kind == item.enterpriseType
        ).firstOrNull;
        if (type != null) controller.setActivityType(type);

        if (context.mounted) context.push('/record/pick');
      }
    } else {
      // It's already an activity, but somehow marked not done? (Shouldn't happen with current logic)
      context.push('/record/pick');
    }
  }
}

/// Opens the AI Co-Pilot (M12).
class _CopilotAction extends StatelessWidget {
  const _CopilotAction();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.auto_awesome_outlined),
      tooltip: 'Co-Pilot',
      onPressed: () => context.push('/copilot'),
    );
  }
}

/// Notification bell in the home app bar — shows an unread badge and opens the
/// in-app inbox (M8).
///
/// With no push service, the badge stays fresh by polling: every 60s while
/// mounted and whenever the app returns to the foreground.
class _NotificationBellAction extends ConsumerStatefulWidget {
  const _NotificationBellAction();

  @override
  ConsumerState<_NotificationBellAction> createState() => _NotificationBellActionState();
}

class _NotificationBellActionState extends ConsumerState<_NotificationBellAction>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 60), (_) {
      ref.invalidate(unreadCountProvider);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(unreadCountProvider);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unread = ref.watch(unreadCountProvider).asData?.value ?? 0;
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed: () => context.push('/notifications'),
        ),
        if (unread > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: GitakoColors.danger,
                borderRadius: BorderRadius.circular(999),
              ),
              constraints: const BoxConstraints(minWidth: 16),
              child: Text(
                unread > 99 ? '99+' : '$unread',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
              ),
            ),
          ),
      ],
    );
  }
}
