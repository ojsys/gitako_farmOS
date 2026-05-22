import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../remote/api_client.dart';

class SyncOp {
  SyncOp({
    required this.table,
    required this.rowId,
    required this.op,
    required this.payload,
    required this.clientSeq,
    this.baseUpdatedAt,
  });

  final String table;
  final String rowId;
  final String op;
  final Map<String, dynamic> payload;
  final int clientSeq;
  final String? baseUpdatedAt;

  Map<String, dynamic> toJson() => {
        'table': table,
        'row_id': rowId,
        'op': op,
        'payload': payload,
        'client_seq': clientSeq,
        if (baseUpdatedAt != null) 'base_updated_at': baseUpdatedAt,
      };
}

class SyncAccepted {
  SyncAccepted({required this.rowId, required this.serverSeq});
  final String rowId;
  final int serverSeq;
}

class SyncConflict {
  SyncConflict({
    required this.rowId,
    required this.serverPayload,
    required this.clientPayload,
  });
  final String rowId;
  final Map<String, dynamic> serverPayload;
  final Map<String, dynamic> clientPayload;
}

class SyncPushResult {
  SyncPushResult({required this.accepted, required this.conflicts});
  final List<SyncAccepted> accepted;
  final List<SyncConflict> conflicts;
}

class SyncChange {
  SyncChange({
    required this.serverSeq,
    required this.table,
    required this.rowId,
    required this.op,
    required this.payload,
  });
  final int serverSeq;
  final String table;
  final String rowId;
  final String op;
  final Map<String, dynamic> payload;
}

class SyncPullResult {
  SyncPullResult({required this.changes, required this.nextSince, required this.hasMore});
  final List<SyncChange> changes;
  final int nextSince;
  final bool hasMore;
}

class SyncApi {
  SyncApi(this._dio);
  final Dio _dio;

  Future<SyncPushResult> push(List<SyncOp> ops) async {
    final resp = await _dio.post(
      '/api/sync/push',
      data: {'ops': ops.map((o) => o.toJson()).toList()},
    );
    final body = resp.data as Map<String, dynamic>;
    return SyncPushResult(
      accepted: [
        for (final raw in (body['accepted'] as List).cast<Map<String, dynamic>>())
          SyncAccepted(
            rowId: raw['row_id'] as String,
            serverSeq: (raw['server_seq'] as num).toInt(),
          )
      ],
      conflicts: [
        for (final raw in (body['conflicts'] as List).cast<Map<String, dynamic>>())
          SyncConflict(
            rowId: raw['row_id'] as String,
            serverPayload: (raw['server_payload'] as Map).cast<String, dynamic>(),
            clientPayload: (raw['client_payload'] as Map).cast<String, dynamic>(),
          )
      ],
    );
  }

  Future<SyncPullResult> pull({required int since, int limit = 500}) async {
    final resp = await _dio.get(
      '/api/sync/pull',
      queryParameters: {'since': since, 'limit': limit},
    );
    final body = resp.data as Map<String, dynamic>;
    return SyncPullResult(
      changes: [
        for (final raw in (body['changes'] as List).cast<Map<String, dynamic>>())
          SyncChange(
            serverSeq: (raw['server_seq'] as num).toInt(),
            table: raw['table'] as String,
            rowId: raw['row_id'] as String,
            op: raw['op'] as String,
            payload: (raw['payload'] as Map?)?.cast<String, dynamic>() ?? const {},
          )
      ],
      nextSince: (body['next_since'] as num).toInt(),
      hasMore: body['has_more'] as bool? ?? false,
    );
  }
}

final syncApiProvider = Provider<SyncApi>((ref) => SyncApi(ref.watch(dioProvider)));
