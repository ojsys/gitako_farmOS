import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/local/database.dart';
import '../../data/repositories/finance_repository.dart';
import '../auth/active_tenant.dart';
import 'add_account_sheet.dart';
import 'add_transaction_sheet.dart';

/// Money tab — modeled on /screens_download/mobile_money_inventory/Money _ cash _ P_L.png.
/// Cash on farm + per-account chips, P&L per enterprise (actual/projected),
/// recent transactions, and a FAB to record a new transaction.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farmAsync = ref.watch(activeFarmProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GitakoColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: const Text('Money',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: GitakoColors.textPrimary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Date-range filter coming with reports')),
              );
            },
          ),
        ],
      ),
      body: farmAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (farm) {
          if (farm == null) return const Center(child: Text('No farm yet.'));
          return _MoneyBody(farmId: farm.id);
        },
      ),
      floatingActionButton: farmAsync.asData?.value != null
          ? FloatingActionButton.extended(
              backgroundColor: GitakoColors.brandDeep,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Add transaction',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              onPressed: () {
                final farm = ref.read(activeFarmProvider).asData?.value;
                if (farm != null) {
                  AddTransactionSheet.show(context, farmId: farm.id);
                }
              },
            )
          : null,
    );
  }
}

class _MoneyBody extends ConsumerWidget {
  const _MoneyBody({required this.farmId});
  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsByFarmProvider(farmId)).asData?.value ?? const [];
    final txns = ref.watch(recentTransactionsProvider(farmId)).asData?.value ?? const [];
    // Local, reactive rollups — update instantly on add / edit / delete.
    final cash = ref.watch(localCashPositionProvider(farmId));
    final pnl = ref.watch(localPnlProvider(farmId));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(cashPositionProvider);
        ref.invalidate(pnlProvider);
        await Future<void>.delayed(const Duration(milliseconds: 400));
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(GitakoSpacing.lg, 0, GitakoSpacing.lg, 100),
        children: [
          const SizedBox(height: GitakoSpacing.sm),
          _CashOnFarmCard(
            accounts: accounts,
            cash: cash,
            onAddAccount: () => AddAccountSheet.show(context, farmId: farmId),
          ),
          const SizedBox(height: GitakoSpacing.md),
          _MonthCard(pnl: pnl),
          const SizedBox(height: GitakoSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('P&L per enterprise',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: GitakoColors.brandSoft,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Text('This season',
                    style: TextStyle(
                      color: GitakoColors.brandDeep, fontSize: 11,
                      fontWeight: FontWeight.w600,
                    )),
              ),
            ],
          ),
          const SizedBox(height: GitakoSpacing.sm),
          if (pnl == null)
            const Center(
                child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else if (pnl.byEnterprise.isEmpty)
            const _EmptyState(
              icon: Icons.show_chart,
              title: 'No enterprise P&L yet',
              sub: 'Tag transactions with an enterprise so they roll up here.',
            )
          else
            for (final row in pnl.byEnterprise)
              Padding(
                padding: const EdgeInsets.only(bottom: GitakoSpacing.sm),
                child: _PnlRow(row: row),
              ),
          const SizedBox(height: GitakoSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent transactions',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text('${txns.length} total',
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: GitakoSpacing.sm),
          if (txns.isEmpty)
            const _EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No transactions yet',
              sub: 'Tap "Add transaction" to record money in or out.',
            )
          else
            for (final t in txns.take(15))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _TxnRow(transaction: t, accounts: accounts, farmId: farmId),
              ),
        ],
      ),
    );
  }
}

class _CashOnFarmCard extends StatelessWidget {
  const _CashOnFarmCard({
    required this.accounts, required this.cash, required this.onAddAccount,
  });
  final List<Account> accounts;
  final CashPosition? cash;
  final VoidCallback onAddAccount;

  @override
  Widget build(BuildContext context) {
    final total = cash?.totalKobo ??
        accounts.fold<int>(0, (s, a) => s + a.balanceKobo);
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF1DD),
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: const Color(0xFFEFD4A1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('CASH ON FARM',
              style: TextStyle(
                color: GitakoColors.textSecondary,
                fontSize: 11, letterSpacing: 0.8, fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 4),
          Text(
            '₦${NumberFormat('#,##0').format(total / 100)}',
            style: const TextStyle(
              fontSize: 32, fontWeight: FontWeight.w700,
              letterSpacing: -0.5, color: GitakoColors.textPrimary,
            ),
          ),
          const SizedBox(height: GitakoSpacing.md),
          if (accounts.isEmpty)
            OutlinedButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add an account'),
              onPressed: onAddAccount,
            )
          else
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final acc in accounts)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _AccountPill(account: acc, cash: cash),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _AddAccountPill(onTap: onAddAccount),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AccountPill extends StatelessWidget {
  const _AccountPill({required this.account, required this.cash});
  final Account account;
  final CashPosition? cash;

  @override
  Widget build(BuildContext context) {
    // Prefer server-snapshot balance when we have one (more authoritative).
    final serverBal = cash?.byAccount
        .where((r) => r.accountId == account.id)
        .map((r) => r.balanceKobo)
        .firstOrNull;
    final bal = serverBal ?? account.balanceKobo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_iconFor(account.type), size: 12, color: GitakoColors.textSecondary),
              const SizedBox(width: 4),
              Text(account.name,
                  style: const TextStyle(fontSize: 11, color: GitakoColors.textSecondary)),
            ],
          ),
          Text(
            '₦${NumberFormat('#,##0').format(bal / 100)}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'cash': return Icons.payments_outlined;
      case 'bank': return Icons.account_balance_outlined;
      case 'momo': return Icons.smartphone_outlined;
      case 'supplier_credit': return Icons.shopping_cart_outlined;
      case 'customer_credit': return Icons.person_outline;
    }
    return Icons.account_balance_wallet_outlined;
  }
}

class _AddAccountPill extends StatelessWidget {
  const _AddAccountPill({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(GitakoRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(GitakoRadius.md),
          border: Border.all(color: GitakoColors.brandDeep),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.add, size: 14, color: GitakoColors.brandDeep),
            SizedBox(width: 4),
            Text('Add account',
                style: TextStyle(
                  color: GitakoColors.brandDeep,
                  fontSize: 12, fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.pnl});
  final PnlSummary? pnl;

  @override
  Widget build(BuildContext context) {
    final inAmt = pnl?.moneyInKobo ?? 0;
    final outAmt = pnl?.moneyOutKobo ?? 0;
    final monthLabel = DateFormat('MMMM').format(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.md),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('This season — $monthLabel',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: GitakoSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Money in',
                        style: TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
                    const SizedBox(height: 2),
                    Text(
                      '+₦${NumberFormat('#,##0').format(inAmt / 100)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 18,
                        color: Color(0xFF1F8B4C),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Money out',
                        style: TextStyle(color: GitakoColors.textSecondary, fontSize: 11)),
                    const SizedBox(height: 2),
                    Text(
                      '−₦${NumberFormat('#,##0').format(outAmt / 100)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 18,
                        color: Color(0xFFB23A2B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PnlRow extends StatelessWidget {
  const _PnlRow({required this.row});
  final PnlEnterpriseRow row;

  @override
  Widget build(BuildContext context) {
    final isCrop = row.type == 'crop_cycle';
    final net = row.netKobo;
    final netColor = net >= 0 ? const Color(0xFF1F8B4C) : const Color(0xFFB23A2B);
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
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: isCrop ? GitakoColors.brandSoft : const Color(0xFFFBEFD7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isCrop ? Icons.grass : Icons.egg_outlined,
              color: isCrop ? GitakoColors.brandDeep : const Color(0xFF8E5A14),
              size: 18,
            ),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(
                  'In ₦${NumberFormat('#,##0').format(row.inKobo / 100)} · Out ₦${NumberFormat('#,##0').format(row.outKobo / 100)}',
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${net >= 0 ? '+' : '−'}₦${NumberFormat('#,##0').format(net.abs() / 100)}',
                style: TextStyle(fontWeight: FontWeight.w700, color: netColor, fontSize: 14),
              ),
              const SizedBox(height: 2),
              _StatusBadge(status: row.status),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final isActual = status == 'actual';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isActual ? GitakoColors.brandSoft : const Color(0xFFFBEFD7),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        isActual ? 'Actual' : 'Projected',
        style: TextStyle(
          color: isActual ? GitakoColors.brandDeep : const Color(0xFF8E5A14),
          fontSize: 10, fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _TxnRow extends ConsumerWidget {
  const _TxnRow({required this.transaction, required this.accounts, required this.farmId});
  final Transaction transaction;
  final List<Account> accounts;
  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acc = accounts.firstWhere(
      (a) => a.id == transaction.accountId,
      orElse: () => _placeholderAccount(),
    );
    final posted = DateTime.tryParse(transaction.postedAt)?.toLocal();
    final timeLabel = posted == null ? '' : DateFormat('MMM d · HH:mm').format(posted);
    final isPositive = transaction.amountKobo > 0;
    final color = isPositive ? const Color(0xFF1F8B4C) : const Color(0xFFB23A2B);
    final edited = transaction.editCount > 0;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        onTap: () => _showActions(context, ref),
        child: Container(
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
            decoration: BoxDecoration(
              color: isPositive ? GitakoColors.brandSoft : const Color(0xFFFBE9E7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isPositive ? Icons.arrow_downward : Icons.arrow_upward,
              color: color, size: 16,
            ),
          ),
          const SizedBox(width: GitakoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description.isNotEmpty
                      ? transaction.description
                      : transaction.kind.toUpperCase(),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  '${acc.name}${transaction.enterpriseName.isNotEmpty ? " · ${transaction.enterpriseName}" : ""} · $timeLabel${edited ? " · edited" : ""}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : '−'}₦${NumberFormat('#,##0').format(transaction.amountKobo.abs() / 100)}',
            style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 14),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.more_vert, size: 18, color: GitakoColors.textSecondary),
        ],
      ),
        ),
      ),
    );
  }

  Account _placeholderAccount() => Account(
        id: transaction.accountId, tenantId: transaction.tenantId, farmId: '',
        type: 'cash', name: 'Unknown', openingBalanceKobo: 0, currency: 'NGN',
        balanceKobo: 0, updatedAt: '', clientSeq: 0,
      );

  Future<void> _showActions(BuildContext context, WidgetRef ref) async {
    final canEdit = transaction.editCount < FinanceRepository.maxEdits;
    await showModalBottomSheet<void>(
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
                  Text(
                    transaction.description.isNotEmpty
                        ? transaction.description
                        : transaction.kind.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.editCount == 0
                        ? 'Not edited yet'
                        : 'Edited ${transaction.editCount} of ${FinanceRepository.maxEdits} times',
                    style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              enabled: canEdit,
              leading: Icon(Icons.edit_outlined,
                  color: canEdit ? GitakoColors.brandDeep : GitakoColors.textSecondary),
              title: const Text('Edit'),
              subtitle: canEdit
                  ? null
                  : const Text('Edit limit reached (4). You can still delete it.'),
              onTap: () {
                Navigator.pop(ctx);
                AddTransactionSheet.show(context, farmId: farmId, existing: transaction);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: GitakoColors.danger),
              title: const Text('Delete', style: TextStyle(color: GitakoColors.danger)),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context, ref);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: const Text(
            'This removes the transaction from your records. This can’t be undone.'),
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
    if (ok == true) {
      await ref.read(financeRepositoryProvider).deleteTransaction(transaction);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entry deleted')),
        );
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GitakoSpacing.lg),
      decoration: BoxDecoration(
        color: GitakoColors.surface,
        borderRadius: BorderRadius.circular(GitakoRadius.md),
        border: Border.all(color: GitakoColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: GitakoColors.textSecondary, size: 36),
          const SizedBox(height: GitakoSpacing.sm),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(sub,
              textAlign: TextAlign.center,
              style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}

