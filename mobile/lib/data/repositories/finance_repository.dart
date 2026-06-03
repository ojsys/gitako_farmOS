import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart' as uuid_pkg;

import '../local/database.dart';
import '../local/database_provider.dart';
import '../remote/api_client.dart';
import '../sync/sync_engine.dart';
import 'enterprise_repository.dart';

/// Read + write operations against the local mirror of Account and
/// Transaction. Plus a thin client for the read-only cash-position + P&L
/// endpoints (server is the source of truth for rollups).
class FinanceRepository {
  FinanceRepository(this._db, this._sync);
  final AppDatabase _db;
  final SyncEngine _sync;
  static const _uuid = uuid_pkg.Uuid();

  // ---------- Accounts ----------

  Stream<List<Account>> watchAccountsByFarm(String farmId) {
    return (_db.select(_db.accounts)
          ..where((t) => t.farmId.equals(farmId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch();
  }

  Future<String> createAccount({
    required String tenantId,
    required String farmId,
    required String name,
    String type = 'cash',
    int openingBalanceKobo = 0,
    String currency = 'NGN',
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      await _db.into(_db.accounts).insert(AccountsCompanion.insert(
            id: id,
            tenantId: tenantId,
            farmId: farmId,
            type: Value(type),
            name: name,
            openingBalanceKobo: Value(openingBalanceKobo),
            balanceKobo: Value(openingBalanceKobo),
            currency: Value(currency),
            updatedAt: now,
            clientSeq: const Value(1),
          ));
      await _sync.enqueueMutation(
        table: 'finance_account',
        rowId: id,
        op: 'insert',
        payload: {
          'farm': farmId,
          'type': type,
          'name': name,
          'opening_balance_kobo': openingBalanceKobo,
          'currency': currency,
        },
        clientSeq: 1,
      );
    });
    return id;
  }

  // ---------- Transactions ----------

  Stream<List<Transaction>> watchRecentTransactionsByFarm(String farmId, {int limit = 30}) {
    return (_db.select(_db.transactions)
          ..where((t) => t.farmId.equals(farmId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.postedAt, mode: OrderingMode.desc)])
          ..limit(limit))
        .watch();
  }

  /// Every non-deleted transaction for a farm. Feeds the *local* Cash on Farm
  /// and P&L rollups so they react instantly to insert / edit / delete —
  /// unlike the server snapshots which lag until the next sync + refetch.
  Stream<List<Transaction>> watchAllTransactionsByFarm(String farmId) {
    return (_db.select(_db.transactions)
          ..where((t) => t.farmId.equals(farmId) & t.deletedAt.isNull()))
        .watch();
  }

  Future<String> recordTransaction({
    required String tenantId,
    required String farmId,
    required String accountId,
    required String kind,
    required int amountKobo,
    String? partyId,
    String? enterpriseId,
    String? enterpriseName,
    String? activityId,
    String description = '',
    DateTime? postedAt,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final postedIso = (postedAt ?? DateTime.now()).toUtc().toIso8601String();
    // Sign by kind: expense always negative.
    final signed = kind == 'expense'
        ? -amountKobo.abs()
        : kind == 'income'
            ? amountKobo.abs()
            : amountKobo;
    await _db.transaction(() async {
      await _db.into(_db.transactions).insert(TransactionsCompanion.insert(
            id: id,
            tenantId: tenantId,
            farmId: farmId,
            accountId: accountId,
            kind: kind,
            amountKobo: signed,
            partyId: Value(partyId),
            enterpriseId: Value(enterpriseId),
            enterpriseName: Value(enterpriseName ?? ''),
            activityId: Value(activityId),
            postedAt: postedIso,
            description: Value(description),
            updatedAt: now,
            clientSeq: const Value(1),
          ));
      await _sync.enqueueMutation(
        table: 'finance_transaction',
        rowId: id,
        op: 'insert',
        payload: {
          'farm': farmId,
          'account': accountId,
          'kind': kind,
          'amount_kobo': signed,
          if (partyId != null) 'party': partyId,
          if (enterpriseId != null) 'enterprise': enterpriseId,
          if (activityId != null) 'activity': activityId,
          'posted_at': postedIso,
          if (description.isNotEmpty) 'description': description,
        },
        clientSeq: 1,
      );
    });
    return id;
  }

  /// Most a transaction may be corrected before it locks (delete still works).
  static const maxEdits = 4;

  /// Correct a mistake on an existing transaction. Re-signs the amount by kind,
  /// bumps `editCount`, and syncs the change. Throws [StateError] once the
  /// edit cap is reached.
  Future<void> updateTransaction({
    required Transaction current,
    required String accountId,
    required String kind,
    required int amountKobo,
    String? enterpriseId,
    String? enterpriseName,
    String description = '',
  }) async {
    if (current.editCount >= maxEdits) {
      throw StateError('This entry has been edited $maxEdits times already.');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final signed = kind == 'expense'
        ? -amountKobo.abs()
        : kind == 'income'
            ? amountKobo.abs()
            : amountKobo;
    final nextSeq = current.clientSeq + 1;
    await _db.transaction(() async {
      await (_db.update(_db.transactions)..where((t) => t.id.equals(current.id))).write(
        TransactionsCompanion(
          accountId: Value(accountId),
          kind: Value(kind),
          amountKobo: Value(signed),
          enterpriseId: Value(enterpriseId),
          enterpriseName: Value(enterpriseName ?? ''),
          description: Value(description),
          editCount: Value(current.editCount + 1),
          updatedAt: Value(now),
          clientSeq: Value(nextSeq),
        ),
      );
      await _sync.enqueueMutation(
        table: 'finance_transaction',
        rowId: current.id,
        op: 'update',
        payload: {
          'account': accountId,
          'kind': kind,
          'amount_kobo': signed,
          'enterprise': enterpriseId,
          'description': description,
        },
        clientSeq: nextSeq,
      );
    });
  }

  /// Soft-delete a transaction the farmer entered by mistake.
  Future<void> deleteTransaction(Transaction current) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final nextSeq = current.clientSeq + 1;
    await _db.transaction(() async {
      await (_db.update(_db.transactions)..where((t) => t.id.equals(current.id))).write(
        TransactionsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          clientSeq: Value(nextSeq),
        ),
      );
      await _sync.enqueueMutation(
        table: 'finance_transaction',
        rowId: current.id,
        op: 'delete',
        payload: const {},
        clientSeq: nextSeq,
      );
    });
  }
}

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  return FinanceRepository(
    ref.watch(databaseProvider),
    ref.watch(syncEngineProvider),
  );
});

final accountsByFarmProvider =
    StreamProvider.family<List<Account>, String>((ref, farmId) {
  return ref.watch(financeRepositoryProvider).watchAccountsByFarm(farmId);
});

final recentTransactionsProvider =
    StreamProvider.family<List<Transaction>, String>((ref, farmId) {
  return ref.watch(financeRepositoryProvider).watchRecentTransactionsByFarm(farmId);
});

final _allTransactionsProvider =
    StreamProvider.family<List<Transaction>, String>((ref, farmId) {
  return ref.watch(financeRepositoryProvider).watchAllTransactionsByFarm(farmId);
});

/// Cash position derived locally (accounts' opening balance + their
/// transactions). Reacts to every local change, so deleting a wrong entry
/// updates "Cash on Farm" immediately, online or off. Null while loading.
final localCashPositionProvider =
    Provider.family<CashPosition?, String>((ref, farmId) {
  final accounts = ref.watch(accountsByFarmProvider(farmId)).asData?.value;
  final txns = ref.watch(_allTransactionsProvider(farmId)).asData?.value;
  if (accounts == null || txns == null) return null;
  var total = 0;
  final rows = <CashPositionRow>[];
  for (final a in accounts) {
    final sum = txns
        .where((t) => t.accountId == a.id)
        .fold<int>(0, (s, t) => s + t.amountKobo);
    final bal = a.openingBalanceKobo + sum;
    total += bal;
    rows.add(CashPositionRow(
        accountId: a.id, name: a.name, type: a.type, balanceKobo: bal));
  }
  return CashPosition(totalKobo: total, byAccount: rows);
});

/// P&L derived locally from transactions (+ enterprise names / lifecycle for
/// the per-enterprise breakdown). Reactive, so edits/deletes flow through.
final localPnlProvider = Provider.family<PnlSummary?, String>((ref, farmId) {
  final txns = ref.watch(_allTransactionsProvider(farmId)).asData?.value;
  if (txns == null) return null;
  final enterprises =
      ref.watch(enterprisesByFarmProvider(farmId)).asData?.value ?? const [];
  final entById = {for (final e in enterprises) e.id: e};

  var moneyIn = 0, moneyOut = 0;
  final inByEnt = <String, int>{}, outByEnt = <String, int>{};
  final nameByEnt = <String, String>{};
  for (final t in txns) {
    if (t.amountKobo >= 0) {
      moneyIn += t.amountKobo;
    } else {
      moneyOut += -t.amountKobo;
    }
    final eid = t.enterpriseId;
    if (eid == null) continue;
    if (t.amountKobo >= 0) {
      inByEnt[eid] = (inByEnt[eid] ?? 0) + t.amountKobo;
    } else {
      outByEnt[eid] = (outByEnt[eid] ?? 0) + (-t.amountKobo);
    }
    if (t.enterpriseName.isNotEmpty) nameByEnt[eid] = t.enterpriseName;
  }

  final rows = <PnlEnterpriseRow>[];
  for (final id in {...inByEnt.keys, ...outByEnt.keys}) {
    final inK = inByEnt[id] ?? 0;
    final outK = outByEnt[id] ?? 0;
    final ent = entById[id];
    rows.add(PnlEnterpriseRow(
      enterpriseId: id,
      name: nameByEnt[id] ?? ent?.name ?? 'Enterprise',
      type: ent?.type ?? '',
      inKobo: inK,
      outKobo: outK,
      netKobo: inK - outK,
      status: ent?.lifecycleState == 'completed' ? 'actual' : 'projected',
    ));
  }
  rows.sort((a, b) => b.netKobo.compareTo(a.netKobo));
  return PnlSummary(
    moneyInKobo: moneyIn,
    moneyOutKobo: moneyOut,
    netKobo: moneyIn - moneyOut,
    byEnterprise: rows,
  );
});

/// Cash-position snapshot from the server. Used for the totals card so we
/// don't drift from server rollups due to in-flight transactions.
class CashPosition {
  CashPosition({required this.totalKobo, required this.byAccount});
  final int totalKobo;
  final List<CashPositionRow> byAccount;
}

class CashPositionRow {
  CashPositionRow({
    required this.accountId,
    required this.name,
    required this.type,
    required this.balanceKobo,
  });
  final String accountId;
  final String name;
  final String type;
  final int balanceKobo;
}

final cashPositionProvider = FutureProvider<CashPosition>((ref) async {
  final dio = ref.watch(dioProvider);
  final resp = await dio.get('/api/finance/cash-position');
  final data = resp.data as Map<String, dynamic>;
  return CashPosition(
    totalKobo: (data['total_kobo'] as num).toInt(),
    byAccount: [
      for (final row in (data['by_account'] as List).cast<Map<String, dynamic>>())
        CashPositionRow(
          accountId: row['account_id'] as String,
          name: row['name'] as String,
          type: row['type'] as String,
          balanceKobo: (row['balance_kobo'] as num).toInt(),
        ),
    ],
  );
});

class PnlSummary {
  PnlSummary({
    required this.moneyInKobo,
    required this.moneyOutKobo,
    required this.netKobo,
    required this.byEnterprise,
  });
  final int moneyInKobo;
  final int moneyOutKobo;
  final int netKobo;
  final List<PnlEnterpriseRow> byEnterprise;
}

class PnlEnterpriseRow {
  PnlEnterpriseRow({
    required this.enterpriseId,
    required this.name,
    required this.type,
    required this.inKobo,
    required this.outKobo,
    required this.netKobo,
    required this.status,
  });
  final String enterpriseId;
  final String name;
  final String type;
  final int inKobo;
  final int outKobo;
  final int netKobo;
  final String status; // 'actual' | 'projected'
}

final pnlProvider = FutureProvider<PnlSummary>((ref) async {
  final dio = ref.watch(dioProvider);
  final resp = await dio.get('/api/finance/pnl');
  final data = resp.data as Map<String, dynamic>;
  return PnlSummary(
    moneyInKobo: (data['money_in_kobo'] as num).toInt(),
    moneyOutKobo: (data['money_out_kobo'] as num).toInt(),
    netKobo: (data['net_kobo'] as num).toInt(),
    byEnterprise: [
      for (final row in (data['by_enterprise'] as List).cast<Map<String, dynamic>>())
        PnlEnterpriseRow(
          enterpriseId: row['enterprise_id'] as String,
          name: row['name'] as String,
          type: row['type'] as String,
          inKobo: (row['in_kobo'] as num).toInt(),
          outKobo: (row['out_kobo'] as num).toInt(),
          netKobo: (row['net_kobo'] as num).toInt(),
          status: row['status'] as String,
        ),
    ],
  );
});
