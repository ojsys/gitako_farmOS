import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sync engine stub.
///
/// Full implementation is deferred to task #10. This file establishes the
/// interface so feature code can depend on `syncEngineProvider` and exercise
/// the API surface (queue, flush, pull). Replace internals with the real
/// outbox flush + push + pull + conflict resolver in the follow-up session.
enum SyncStatus { idle, syncing, conflicts, offline, error }

class SyncEngine {
  SyncEngine();

  Future<void> enqueue({
    required String table,
    required String rowId,
    required String op,
    required Map<String, dynamic> payload,
    String? baseUpdatedAt,
  }) async {
    // TODO(#10): write to Drift Outbox.
  }

  Future<void> flush() async {
    // TODO(#10): POST /api/sync/push with outbox batch.
  }

  Future<void> pull() async {
    // TODO(#10): GET /api/sync/pull?since=cursor; apply to Drift.
  }

  Stream<SyncStatus> statusStream() async* {
    yield SyncStatus.idle;
  }
}

final syncEngineProvider = Provider<SyncEngine>((ref) => SyncEngine());
