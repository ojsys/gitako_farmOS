// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _targetTableMeta = const VerificationMeta(
    'targetTable',
  );
  @override
  late final GeneratedColumn<String> targetTable = GeneratedColumn<String>(
    'table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUpdatedAtMeta = const VerificationMeta(
    'baseUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> baseUpdatedAt = GeneratedColumn<String>(
    'base_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    targetTable,
    rowId,
    op,
    payloadJson,
    clientSeq,
    baseUpdatedAt,
    attempts,
    lastError,
    queuedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('table')) {
      context.handle(
        _targetTableMeta,
        targetTable.isAcceptableOrUnknown(data['table']!, _targetTableMeta),
      );
    } else if (isInserting) {
      context.missing(_targetTableMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    } else if (isInserting) {
      context.missing(_clientSeqMeta);
    }
    if (data.containsKey('base_updated_at')) {
      context.handle(
        _baseUpdatedAtMeta,
        baseUpdatedAt.isAcceptableOrUnknown(
          data['base_updated_at']!,
          _baseUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      targetTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
      baseUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_updated_at'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int id;
  final String targetTable;
  final String rowId;
  final String op;
  final String payloadJson;
  final int clientSeq;
  final String? baseUpdatedAt;
  final int attempts;
  final String? lastError;
  final DateTime queuedAt;
  const OutboxEntry({
    required this.id,
    required this.targetTable,
    required this.rowId,
    required this.op,
    required this.payloadJson,
    required this.clientSeq,
    this.baseUpdatedAt,
    required this.attempts,
    this.lastError,
    required this.queuedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['table'] = Variable<String>(targetTable);
    map['row_id'] = Variable<String>(rowId);
    map['op'] = Variable<String>(op);
    map['payload_json'] = Variable<String>(payloadJson);
    map['client_seq'] = Variable<int>(clientSeq);
    if (!nullToAbsent || baseUpdatedAt != null) {
      map['base_updated_at'] = Variable<String>(baseUpdatedAt);
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['queued_at'] = Variable<DateTime>(queuedAt);
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      id: Value(id),
      targetTable: Value(targetTable),
      rowId: Value(rowId),
      op: Value(op),
      payloadJson: Value(payloadJson),
      clientSeq: Value(clientSeq),
      baseUpdatedAt: baseUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(baseUpdatedAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      queuedAt: Value(queuedAt),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      targetTable: serializer.fromJson<String>(json['targetTable']),
      rowId: serializer.fromJson<String>(json['rowId']),
      op: serializer.fromJson<String>(json['op']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
      baseUpdatedAt: serializer.fromJson<String?>(json['baseUpdatedAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'targetTable': serializer.toJson<String>(targetTable),
      'rowId': serializer.toJson<String>(rowId),
      'op': serializer.toJson<String>(op),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'clientSeq': serializer.toJson<int>(clientSeq),
      'baseUpdatedAt': serializer.toJson<String?>(baseUpdatedAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
    };
  }

  OutboxEntry copyWith({
    int? id,
    String? targetTable,
    String? rowId,
    String? op,
    String? payloadJson,
    int? clientSeq,
    Value<String?> baseUpdatedAt = const Value.absent(),
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    DateTime? queuedAt,
  }) => OutboxEntry(
    id: id ?? this.id,
    targetTable: targetTable ?? this.targetTable,
    rowId: rowId ?? this.rowId,
    op: op ?? this.op,
    payloadJson: payloadJson ?? this.payloadJson,
    clientSeq: clientSeq ?? this.clientSeq,
    baseUpdatedAt: baseUpdatedAt.present
        ? baseUpdatedAt.value
        : this.baseUpdatedAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    queuedAt: queuedAt ?? this.queuedAt,
  );
  OutboxEntry copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      targetTable: data.targetTable.present
          ? data.targetTable.value
          : this.targetTable,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      op: data.op.present ? data.op.value : this.op,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
      baseUpdatedAt: data.baseUpdatedAt.present
          ? data.baseUpdatedAt.value
          : this.baseUpdatedAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('targetTable: $targetTable, ')
          ..write('rowId: $rowId, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('baseUpdatedAt: $baseUpdatedAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    targetTable,
    rowId,
    op,
    payloadJson,
    clientSeq,
    baseUpdatedAt,
    attempts,
    lastError,
    queuedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.targetTable == this.targetTable &&
          other.rowId == this.rowId &&
          other.op == this.op &&
          other.payloadJson == this.payloadJson &&
          other.clientSeq == this.clientSeq &&
          other.baseUpdatedAt == this.baseUpdatedAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.queuedAt == this.queuedAt);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> id;
  final Value<String> targetTable;
  final Value<String> rowId;
  final Value<String> op;
  final Value<String> payloadJson;
  final Value<int> clientSeq;
  final Value<String?> baseUpdatedAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> queuedAt;
  const OutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.targetTable = const Value.absent(),
    this.rowId = const Value.absent(),
    this.op = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.baseUpdatedAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.queuedAt = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String targetTable,
    required String rowId,
    required String op,
    required String payloadJson,
    required int clientSeq,
    this.baseUpdatedAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.queuedAt = const Value.absent(),
  }) : targetTable = Value(targetTable),
       rowId = Value(rowId),
       op = Value(op),
       payloadJson = Value(payloadJson),
       clientSeq = Value(clientSeq);
  static Insertable<OutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? targetTable,
    Expression<String>? rowId,
    Expression<String>? op,
    Expression<String>? payloadJson,
    Expression<int>? clientSeq,
    Expression<String>? baseUpdatedAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? queuedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetTable != null) 'table': targetTable,
      if (rowId != null) 'row_id': rowId,
      if (op != null) 'op': op,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (baseUpdatedAt != null) 'base_updated_at': baseUpdatedAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (queuedAt != null) 'queued_at': queuedAt,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? targetTable,
    Value<String>? rowId,
    Value<String>? op,
    Value<String>? payloadJson,
    Value<int>? clientSeq,
    Value<String?>? baseUpdatedAt,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime>? queuedAt,
  }) {
    return OutboxEntriesCompanion(
      id: id ?? this.id,
      targetTable: targetTable ?? this.targetTable,
      rowId: rowId ?? this.rowId,
      op: op ?? this.op,
      payloadJson: payloadJson ?? this.payloadJson,
      clientSeq: clientSeq ?? this.clientSeq,
      baseUpdatedAt: baseUpdatedAt ?? this.baseUpdatedAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      queuedAt: queuedAt ?? this.queuedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetTable.present) {
      map['table'] = Variable<String>(targetTable.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (baseUpdatedAt.present) {
      map['base_updated_at'] = Variable<String>(baseUpdatedAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('targetTable: $targetTable, ')
          ..write('rowId: $rowId, ')
          ..write('op: $op, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('baseUpdatedAt: $baseUpdatedAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncNotesTable extends SyncNotes
    with TableInfo<$SyncNotesTable, SyncNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    title,
    body,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_note';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $SyncNotesTable createAlias(String alias) {
    return $SyncNotesTable(attachedDatabase, alias);
  }
}

class SyncNote extends DataClass implements Insertable<SyncNote> {
  final String id;
  final String tenantId;
  final String title;
  final String body;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const SyncNote({
    required this.id,
    required this.tenantId,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  SyncNotesCompanion toCompanion(bool nullToAbsent) {
    return SyncNotesCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      title: Value(title),
      body: Value(body),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory SyncNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncNote(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  SyncNote copyWith({
    String? id,
    String? tenantId,
    String? title,
    String? body,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => SyncNote(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    title: title ?? this.title,
    body: body ?? this.body,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  SyncNote copyWithCompanion(SyncNotesCompanion data) {
    return SyncNote(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncNote(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tenantId, title, body, updatedAt, deletedAt, clientSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncNote &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.title == this.title &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class SyncNotesCompanion extends UpdateCompanion<SyncNote> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> title;
  final Value<String> body;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const SyncNotesCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncNotesCompanion.insert({
    required String id,
    required String tenantId,
    required String title,
    this.body = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       title = Value(title),
       updatedAt = Value(updatedAt);
  static Insertable<SyncNote> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? title,
    Value<String>? body,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return SyncNotesCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncNotesCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncTagsTable extends SyncTags with TableInfo<$SyncTagsTable, SyncTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('green'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    name,
    color,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_tag';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncTag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $SyncTagsTable createAlias(String alias) {
    return $SyncTagsTable(attachedDatabase, alias);
  }
}

class SyncTag extends DataClass implements Insertable<SyncTag> {
  final String id;
  final String tenantId;
  final String name;
  final String color;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const SyncTag({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.color,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<String>(color);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  SyncTagsCompanion toCompanion(bool nullToAbsent) {
    return SyncTagsCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      name: Value(name),
      color: Value(color),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory SyncTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncTag(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String>(json['color']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String>(color),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  SyncTag copyWith({
    String? id,
    String? tenantId,
    String? name,
    String? color,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => SyncTag(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    name: name ?? this.name,
    color: color ?? this.color,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  SyncTag copyWithCompanion(SyncTagsCompanion data) {
    return SyncTag(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncTag(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tenantId, name, color, updatedAt, deletedAt, clientSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncTag &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.name == this.name &&
          other.color == this.color &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class SyncTagsCompanion extends UpdateCompanion<SyncTag> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> name;
  final Value<String> color;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const SyncTagsCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncTagsCompanion.insert({
    required String id,
    required String tenantId,
    required String name,
    this.color = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<SyncTag> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? name,
    Expression<String>? color,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncTagsCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? name,
    Value<String>? color,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return SyncTagsCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      name: name ?? this.name,
      color: color ?? this.color,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncTagsCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FarmsTable extends Farms with TableInfo<$FarmsTable, Farm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FarmsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationLatMeta = const VerificationMeta(
    'locationLat',
  );
  @override
  late final GeneratedColumn<double> locationLat = GeneratedColumn<double>(
    'location_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationLngMeta = const VerificationMeta(
    'locationLng',
  );
  @override
  late final GeneratedColumn<double> locationLng = GeneratedColumn<double>(
    'location_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _boundaryGeojsonMeta = const VerificationMeta(
    'boundaryGeojson',
  );
  @override
  late final GeneratedColumn<String> boundaryGeojson = GeneratedColumn<String>(
    'boundary_geojson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressTextMeta = const VerificationMeta(
    'addressText',
  );
  @override
  late final GeneratedColumn<String> addressText = GeneratedColumn<String>(
    'address_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _modulesEnabledJsonMeta =
      const VerificationMeta('modulesEnabledJson');
  @override
  late final GeneratedColumn<String> modulesEnabledJson =
      GeneratedColumn<String>(
        'modules_enabled_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    ownerUserId,
    locationLat,
    locationLng,
    boundaryGeojson,
    addressText,
    region,
    modulesEnabledJson,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farms_farm';
  @override
  VerificationContext validateIntegrity(
    Insertable<Farm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('location_lat')) {
      context.handle(
        _locationLatMeta,
        locationLat.isAcceptableOrUnknown(
          data['location_lat']!,
          _locationLatMeta,
        ),
      );
    }
    if (data.containsKey('location_lng')) {
      context.handle(
        _locationLngMeta,
        locationLng.isAcceptableOrUnknown(
          data['location_lng']!,
          _locationLngMeta,
        ),
      );
    }
    if (data.containsKey('boundary_geojson')) {
      context.handle(
        _boundaryGeojsonMeta,
        boundaryGeojson.isAcceptableOrUnknown(
          data['boundary_geojson']!,
          _boundaryGeojsonMeta,
        ),
      );
    }
    if (data.containsKey('address_text')) {
      context.handle(
        _addressTextMeta,
        addressText.isAcceptableOrUnknown(
          data['address_text']!,
          _addressTextMeta,
        ),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('modules_enabled_json')) {
      context.handle(
        _modulesEnabledJsonMeta,
        modulesEnabledJson.isAcceptableOrUnknown(
          data['modules_enabled_json']!,
          _modulesEnabledJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Farm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Farm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      locationLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}location_lat'],
      ),
      locationLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}location_lng'],
      ),
      boundaryGeojson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}boundary_geojson'],
      ),
      addressText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_text'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      )!,
      modulesEnabledJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modules_enabled_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $FarmsTable createAlias(String alias) {
    return $FarmsTable(attachedDatabase, alias);
  }
}

class Farm extends DataClass implements Insertable<Farm> {
  final String id;
  final String name;
  final String ownerUserId;
  final double? locationLat;
  final double? locationLng;
  final String? boundaryGeojson;
  final String addressText;
  final String region;
  final String modulesEnabledJson;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Farm({
    required this.id,
    required this.name,
    required this.ownerUserId,
    this.locationLat,
    this.locationLng,
    this.boundaryGeojson,
    required this.addressText,
    required this.region,
    required this.modulesEnabledJson,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || locationLat != null) {
      map['location_lat'] = Variable<double>(locationLat);
    }
    if (!nullToAbsent || locationLng != null) {
      map['location_lng'] = Variable<double>(locationLng);
    }
    if (!nullToAbsent || boundaryGeojson != null) {
      map['boundary_geojson'] = Variable<String>(boundaryGeojson);
    }
    map['address_text'] = Variable<String>(addressText);
    map['region'] = Variable<String>(region);
    map['modules_enabled_json'] = Variable<String>(modulesEnabledJson);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  FarmsCompanion toCompanion(bool nullToAbsent) {
    return FarmsCompanion(
      id: Value(id),
      name: Value(name),
      ownerUserId: Value(ownerUserId),
      locationLat: locationLat == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLat),
      locationLng: locationLng == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLng),
      boundaryGeojson: boundaryGeojson == null && nullToAbsent
          ? const Value.absent()
          : Value(boundaryGeojson),
      addressText: Value(addressText),
      region: Value(region),
      modulesEnabledJson: Value(modulesEnabledJson),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Farm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Farm(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      locationLat: serializer.fromJson<double?>(json['locationLat']),
      locationLng: serializer.fromJson<double?>(json['locationLng']),
      boundaryGeojson: serializer.fromJson<String?>(json['boundaryGeojson']),
      addressText: serializer.fromJson<String>(json['addressText']),
      region: serializer.fromJson<String>(json['region']),
      modulesEnabledJson: serializer.fromJson<String>(
        json['modulesEnabledJson'],
      ),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'locationLat': serializer.toJson<double?>(locationLat),
      'locationLng': serializer.toJson<double?>(locationLng),
      'boundaryGeojson': serializer.toJson<String?>(boundaryGeojson),
      'addressText': serializer.toJson<String>(addressText),
      'region': serializer.toJson<String>(region),
      'modulesEnabledJson': serializer.toJson<String>(modulesEnabledJson),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Farm copyWith({
    String? id,
    String? name,
    String? ownerUserId,
    Value<double?> locationLat = const Value.absent(),
    Value<double?> locationLng = const Value.absent(),
    Value<String?> boundaryGeojson = const Value.absent(),
    String? addressText,
    String? region,
    String? modulesEnabledJson,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Farm(
    id: id ?? this.id,
    name: name ?? this.name,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    locationLat: locationLat.present ? locationLat.value : this.locationLat,
    locationLng: locationLng.present ? locationLng.value : this.locationLng,
    boundaryGeojson: boundaryGeojson.present
        ? boundaryGeojson.value
        : this.boundaryGeojson,
    addressText: addressText ?? this.addressText,
    region: region ?? this.region,
    modulesEnabledJson: modulesEnabledJson ?? this.modulesEnabledJson,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Farm copyWithCompanion(FarmsCompanion data) {
    return Farm(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      locationLat: data.locationLat.present
          ? data.locationLat.value
          : this.locationLat,
      locationLng: data.locationLng.present
          ? data.locationLng.value
          : this.locationLng,
      boundaryGeojson: data.boundaryGeojson.present
          ? data.boundaryGeojson.value
          : this.boundaryGeojson,
      addressText: data.addressText.present
          ? data.addressText.value
          : this.addressText,
      region: data.region.present ? data.region.value : this.region,
      modulesEnabledJson: data.modulesEnabledJson.present
          ? data.modulesEnabledJson.value
          : this.modulesEnabledJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Farm(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLng: $locationLng, ')
          ..write('boundaryGeojson: $boundaryGeojson, ')
          ..write('addressText: $addressText, ')
          ..write('region: $region, ')
          ..write('modulesEnabledJson: $modulesEnabledJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    ownerUserId,
    locationLat,
    locationLng,
    boundaryGeojson,
    addressText,
    region,
    modulesEnabledJson,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Farm &&
          other.id == this.id &&
          other.name == this.name &&
          other.ownerUserId == this.ownerUserId &&
          other.locationLat == this.locationLat &&
          other.locationLng == this.locationLng &&
          other.boundaryGeojson == this.boundaryGeojson &&
          other.addressText == this.addressText &&
          other.region == this.region &&
          other.modulesEnabledJson == this.modulesEnabledJson &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class FarmsCompanion extends UpdateCompanion<Farm> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> ownerUserId;
  final Value<double?> locationLat;
  final Value<double?> locationLng;
  final Value<String?> boundaryGeojson;
  final Value<String> addressText;
  final Value<String> region;
  final Value<String> modulesEnabledJson;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const FarmsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.locationLat = const Value.absent(),
    this.locationLng = const Value.absent(),
    this.boundaryGeojson = const Value.absent(),
    this.addressText = const Value.absent(),
    this.region = const Value.absent(),
    this.modulesEnabledJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FarmsCompanion.insert({
    required String id,
    required String name,
    required String ownerUserId,
    this.locationLat = const Value.absent(),
    this.locationLng = const Value.absent(),
    this.boundaryGeojson = const Value.absent(),
    this.addressText = const Value.absent(),
    this.region = const Value.absent(),
    this.modulesEnabledJson = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       ownerUserId = Value(ownerUserId),
       updatedAt = Value(updatedAt);
  static Insertable<Farm> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? ownerUserId,
    Expression<double>? locationLat,
    Expression<double>? locationLng,
    Expression<String>? boundaryGeojson,
    Expression<String>? addressText,
    Expression<String>? region,
    Expression<String>? modulesEnabledJson,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (locationLat != null) 'location_lat': locationLat,
      if (locationLng != null) 'location_lng': locationLng,
      if (boundaryGeojson != null) 'boundary_geojson': boundaryGeojson,
      if (addressText != null) 'address_text': addressText,
      if (region != null) 'region': region,
      if (modulesEnabledJson != null)
        'modules_enabled_json': modulesEnabledJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FarmsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? ownerUserId,
    Value<double?>? locationLat,
    Value<double?>? locationLng,
    Value<String?>? boundaryGeojson,
    Value<String>? addressText,
    Value<String>? region,
    Value<String>? modulesEnabledJson,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return FarmsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      boundaryGeojson: boundaryGeojson ?? this.boundaryGeojson,
      addressText: addressText ?? this.addressText,
      region: region ?? this.region,
      modulesEnabledJson: modulesEnabledJson ?? this.modulesEnabledJson,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (locationLat.present) {
      map['location_lat'] = Variable<double>(locationLat.value);
    }
    if (locationLng.present) {
      map['location_lng'] = Variable<double>(locationLng.value);
    }
    if (boundaryGeojson.present) {
      map['boundary_geojson'] = Variable<String>(boundaryGeojson.value);
    }
    if (addressText.present) {
      map['address_text'] = Variable<String>(addressText.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (modulesEnabledJson.present) {
      map['modules_enabled_json'] = Variable<String>(modulesEnabledJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FarmsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLng: $locationLng, ')
          ..write('boundaryGeojson: $boundaryGeojson, ')
          ..write('addressText: $addressText, ')
          ..write('region: $region, ')
          ..write('modulesEnabledJson: $modulesEnabledJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StaffMembershipsTable extends StaffMemberships
    with TableInfo<$StaffMembershipsTable, StaffMembership> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaffMembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userPhoneMeta = const VerificationMeta(
    'userPhone',
  );
  @override
  late final GeneratedColumn<String> userPhone = GeneratedColumn<String>(
    'user_phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _userNameMeta = const VerificationMeta(
    'userName',
  );
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
    'user_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _invitedAtMeta = const VerificationMeta(
    'invitedAt',
  );
  @override
  late final GeneratedColumn<String> invitedAt = GeneratedColumn<String>(
    'invited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<String> acceptedAt = GeneratedColumn<String>(
    'accepted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    farmId,
    role,
    userPhone,
    userName,
    invitedAt,
    acceptedAt,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farms_staffmembership';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaffMembership> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('user_phone')) {
      context.handle(
        _userPhoneMeta,
        userPhone.isAcceptableOrUnknown(data['user_phone']!, _userPhoneMeta),
      );
    }
    if (data.containsKey('user_name')) {
      context.handle(
        _userNameMeta,
        userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta),
      );
    }
    if (data.containsKey('invited_at')) {
      context.handle(
        _invitedAtMeta,
        invitedAt.isAcceptableOrUnknown(data['invited_at']!, _invitedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_invitedAtMeta);
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StaffMembership map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaffMembership(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      userPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_phone'],
      )!,
      userName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_name'],
      )!,
      invitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invited_at'],
      )!,
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accepted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $StaffMembershipsTable createAlias(String alias) {
    return $StaffMembershipsTable(attachedDatabase, alias);
  }
}

class StaffMembership extends DataClass implements Insertable<StaffMembership> {
  final String id;
  final String userId;
  final String farmId;
  final String role;
  final String userPhone;
  final String userName;
  final String invitedAt;
  final String? acceptedAt;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const StaffMembership({
    required this.id,
    required this.userId,
    required this.farmId,
    required this.role,
    required this.userPhone,
    required this.userName,
    required this.invitedAt,
    this.acceptedAt,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['farm_id'] = Variable<String>(farmId);
    map['role'] = Variable<String>(role);
    map['user_phone'] = Variable<String>(userPhone);
    map['user_name'] = Variable<String>(userName);
    map['invited_at'] = Variable<String>(invitedAt);
    if (!nullToAbsent || acceptedAt != null) {
      map['accepted_at'] = Variable<String>(acceptedAt);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  StaffMembershipsCompanion toCompanion(bool nullToAbsent) {
    return StaffMembershipsCompanion(
      id: Value(id),
      userId: Value(userId),
      farmId: Value(farmId),
      role: Value(role),
      userPhone: Value(userPhone),
      userName: Value(userName),
      invitedAt: Value(invitedAt),
      acceptedAt: acceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory StaffMembership.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaffMembership(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      farmId: serializer.fromJson<String>(json['farmId']),
      role: serializer.fromJson<String>(json['role']),
      userPhone: serializer.fromJson<String>(json['userPhone']),
      userName: serializer.fromJson<String>(json['userName']),
      invitedAt: serializer.fromJson<String>(json['invitedAt']),
      acceptedAt: serializer.fromJson<String?>(json['acceptedAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'farmId': serializer.toJson<String>(farmId),
      'role': serializer.toJson<String>(role),
      'userPhone': serializer.toJson<String>(userPhone),
      'userName': serializer.toJson<String>(userName),
      'invitedAt': serializer.toJson<String>(invitedAt),
      'acceptedAt': serializer.toJson<String?>(acceptedAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  StaffMembership copyWith({
    String? id,
    String? userId,
    String? farmId,
    String? role,
    String? userPhone,
    String? userName,
    String? invitedAt,
    Value<String?> acceptedAt = const Value.absent(),
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => StaffMembership(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    farmId: farmId ?? this.farmId,
    role: role ?? this.role,
    userPhone: userPhone ?? this.userPhone,
    userName: userName ?? this.userName,
    invitedAt: invitedAt ?? this.invitedAt,
    acceptedAt: acceptedAt.present ? acceptedAt.value : this.acceptedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  StaffMembership copyWithCompanion(StaffMembershipsCompanion data) {
    return StaffMembership(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      role: data.role.present ? data.role.value : this.role,
      userPhone: data.userPhone.present ? data.userPhone.value : this.userPhone,
      userName: data.userName.present ? data.userName.value : this.userName,
      invitedAt: data.invitedAt.present ? data.invitedAt.value : this.invitedAt,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaffMembership(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('farmId: $farmId, ')
          ..write('role: $role, ')
          ..write('userPhone: $userPhone, ')
          ..write('userName: $userName, ')
          ..write('invitedAt: $invitedAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    farmId,
    role,
    userPhone,
    userName,
    invitedAt,
    acceptedAt,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaffMembership &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.farmId == this.farmId &&
          other.role == this.role &&
          other.userPhone == this.userPhone &&
          other.userName == this.userName &&
          other.invitedAt == this.invitedAt &&
          other.acceptedAt == this.acceptedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class StaffMembershipsCompanion extends UpdateCompanion<StaffMembership> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> farmId;
  final Value<String> role;
  final Value<String> userPhone;
  final Value<String> userName;
  final Value<String> invitedAt;
  final Value<String?> acceptedAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const StaffMembershipsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.farmId = const Value.absent(),
    this.role = const Value.absent(),
    this.userPhone = const Value.absent(),
    this.userName = const Value.absent(),
    this.invitedAt = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StaffMembershipsCompanion.insert({
    required String id,
    required String userId,
    required String farmId,
    required String role,
    this.userPhone = const Value.absent(),
    this.userName = const Value.absent(),
    required String invitedAt,
    this.acceptedAt = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       farmId = Value(farmId),
       role = Value(role),
       invitedAt = Value(invitedAt),
       updatedAt = Value(updatedAt);
  static Insertable<StaffMembership> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? farmId,
    Expression<String>? role,
    Expression<String>? userPhone,
    Expression<String>? userName,
    Expression<String>? invitedAt,
    Expression<String>? acceptedAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (farmId != null) 'farm_id': farmId,
      if (role != null) 'role': role,
      if (userPhone != null) 'user_phone': userPhone,
      if (userName != null) 'user_name': userName,
      if (invitedAt != null) 'invited_at': invitedAt,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StaffMembershipsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? farmId,
    Value<String>? role,
    Value<String>? userPhone,
    Value<String>? userName,
    Value<String>? invitedAt,
    Value<String?>? acceptedAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return StaffMembershipsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      farmId: farmId ?? this.farmId,
      role: role ?? this.role,
      userPhone: userPhone ?? this.userPhone,
      userName: userName ?? this.userName,
      invitedAt: invitedAt ?? this.invitedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (userPhone.present) {
      map['user_phone'] = Variable<String>(userPhone.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (invitedAt.present) {
      map['invited_at'] = Variable<String>(invitedAt.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<String>(acceptedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StaffMembershipsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('farmId: $farmId, ')
          ..write('role: $role, ')
          ..write('userPhone: $userPhone, ')
          ..write('userName: $userName, ')
          ..write('invitedAt: $invitedAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartiesTable extends Parties with TableInfo<$PartiesTable, Party> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactJsonMeta = const VerificationMeta(
    'contactJson',
  );
  @override
  late final GeneratedColumn<String> contactJson = GeneratedColumn<String>(
    'contact_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    name,
    kind,
    contactJson,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farms_party';
  @override
  VerificationContext validateIntegrity(
    Insertable<Party> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('contact_json')) {
      context.handle(
        _contactJsonMeta,
        contactJson.isAcceptableOrUnknown(
          data['contact_json']!,
          _contactJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Party map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Party(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      contactJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $PartiesTable createAlias(String alias) {
    return $PartiesTable(attachedDatabase, alias);
  }
}

class Party extends DataClass implements Insertable<Party> {
  final String id;
  final String tenantId;
  final String name;
  final String kind;
  final String contactJson;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Party({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.kind,
    required this.contactJson,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['contact_json'] = Variable<String>(contactJson);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  PartiesCompanion toCompanion(bool nullToAbsent) {
    return PartiesCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      name: Value(name),
      kind: Value(kind),
      contactJson: Value(contactJson),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Party.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Party(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      contactJson: serializer.fromJson<String>(json['contactJson']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'contactJson': serializer.toJson<String>(contactJson),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Party copyWith({
    String? id,
    String? tenantId,
    String? name,
    String? kind,
    String? contactJson,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Party(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    contactJson: contactJson ?? this.contactJson,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Party copyWithCompanion(PartiesCompanion data) {
    return Party(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      contactJson: data.contactJson.present
          ? data.contactJson.value
          : this.contactJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Party(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('contactJson: $contactJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    name,
    kind,
    contactJson,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Party &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.contactJson == this.contactJson &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class PartiesCompanion extends UpdateCompanion<Party> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> name;
  final Value<String> kind;
  final Value<String> contactJson;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const PartiesCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.contactJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartiesCompanion.insert({
    required String id,
    required String tenantId,
    required String name,
    required String kind,
    this.contactJson = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       name = Value(name),
       kind = Value(kind),
       updatedAt = Value(updatedAt);
  static Insertable<Party> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? contactJson,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (contactJson != null) 'contact_json': contactJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartiesCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? name,
    Value<String>? kind,
    Value<String>? contactJson,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return PartiesCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      contactJson: contactJson ?? this.contactJson,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (contactJson.present) {
      map['contact_json'] = Variable<String>(contactJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartiesCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('contactJson: $contactJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EnterprisesTable extends Enterprises
    with TableInfo<$EnterprisesTable, Enterprise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnterprisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lifecycleStateMeta = const VerificationMeta(
    'lifecycleState',
  );
  @override
  late final GeneratedColumn<String> lifecycleState = GeneratedColumn<String>(
    'lifecycle_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('planned'),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attrsJsonMeta = const VerificationMeta(
    'attrsJson',
  );
  @override
  late final GeneratedColumn<String> attrsJson = GeneratedColumn<String>(
    'attrs_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    farmId,
    type,
    name,
    lifecycleState,
    startDate,
    endDate,
    attrsJson,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'enterprises_enterprise';
  @override
  VerificationContext validateIntegrity(
    Insertable<Enterprise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lifecycle_state')) {
      context.handle(
        _lifecycleStateMeta,
        lifecycleState.isAcceptableOrUnknown(
          data['lifecycle_state']!,
          _lifecycleStateMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('attrs_json')) {
      context.handle(
        _attrsJsonMeta,
        attrsJson.isAcceptableOrUnknown(data['attrs_json']!, _attrsJsonMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Enterprise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Enterprise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lifecycleState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lifecycle_state'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      attrsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attrs_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $EnterprisesTable createAlias(String alias) {
    return $EnterprisesTable(attachedDatabase, alias);
  }
}

class Enterprise extends DataClass implements Insertable<Enterprise> {
  final String id;
  final String tenantId;
  final String farmId;
  final String type;
  final String name;
  final String lifecycleState;
  final String? startDate;
  final String? endDate;
  final String attrsJson;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Enterprise({
    required this.id,
    required this.tenantId,
    required this.farmId,
    required this.type,
    required this.name,
    required this.lifecycleState,
    this.startDate,
    this.endDate,
    required this.attrsJson,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['farm_id'] = Variable<String>(farmId);
    map['type'] = Variable<String>(type);
    map['name'] = Variable<String>(name);
    map['lifecycle_state'] = Variable<String>(lifecycleState);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['attrs_json'] = Variable<String>(attrsJson);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  EnterprisesCompanion toCompanion(bool nullToAbsent) {
    return EnterprisesCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      farmId: Value(farmId),
      type: Value(type),
      name: Value(name),
      lifecycleState: Value(lifecycleState),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      attrsJson: Value(attrsJson),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Enterprise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Enterprise(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      farmId: serializer.fromJson<String>(json['farmId']),
      type: serializer.fromJson<String>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      lifecycleState: serializer.fromJson<String>(json['lifecycleState']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      attrsJson: serializer.fromJson<String>(json['attrsJson']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'farmId': serializer.toJson<String>(farmId),
      'type': serializer.toJson<String>(type),
      'name': serializer.toJson<String>(name),
      'lifecycleState': serializer.toJson<String>(lifecycleState),
      'startDate': serializer.toJson<String?>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'attrsJson': serializer.toJson<String>(attrsJson),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Enterprise copyWith({
    String? id,
    String? tenantId,
    String? farmId,
    String? type,
    String? name,
    String? lifecycleState,
    Value<String?> startDate = const Value.absent(),
    Value<String?> endDate = const Value.absent(),
    String? attrsJson,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Enterprise(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    farmId: farmId ?? this.farmId,
    type: type ?? this.type,
    name: name ?? this.name,
    lifecycleState: lifecycleState ?? this.lifecycleState,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    attrsJson: attrsJson ?? this.attrsJson,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Enterprise copyWithCompanion(EnterprisesCompanion data) {
    return Enterprise(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      lifecycleState: data.lifecycleState.present
          ? data.lifecycleState.value
          : this.lifecycleState,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      attrsJson: data.attrsJson.present ? data.attrsJson.value : this.attrsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Enterprise(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('attrsJson: $attrsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    farmId,
    type,
    name,
    lifecycleState,
    startDate,
    endDate,
    attrsJson,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Enterprise &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.farmId == this.farmId &&
          other.type == this.type &&
          other.name == this.name &&
          other.lifecycleState == this.lifecycleState &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.attrsJson == this.attrsJson &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class EnterprisesCompanion extends UpdateCompanion<Enterprise> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> farmId;
  final Value<String> type;
  final Value<String> name;
  final Value<String> lifecycleState;
  final Value<String?> startDate;
  final Value<String?> endDate;
  final Value<String> attrsJson;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const EnterprisesCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.farmId = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.lifecycleState = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.attrsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnterprisesCompanion.insert({
    required String id,
    required String tenantId,
    required String farmId,
    required String type,
    required String name,
    this.lifecycleState = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.attrsJson = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       farmId = Value(farmId),
       type = Value(type),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<Enterprise> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? farmId,
    Expression<String>? type,
    Expression<String>? name,
    Expression<String>? lifecycleState,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? attrsJson,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (farmId != null) 'farm_id': farmId,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (lifecycleState != null) 'lifecycle_state': lifecycleState,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (attrsJson != null) 'attrs_json': attrsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnterprisesCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? farmId,
    Value<String>? type,
    Value<String>? name,
    Value<String>? lifecycleState,
    Value<String?>? startDate,
    Value<String?>? endDate,
    Value<String>? attrsJson,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return EnterprisesCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      farmId: farmId ?? this.farmId,
      type: type ?? this.type,
      name: name ?? this.name,
      lifecycleState: lifecycleState ?? this.lifecycleState,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      attrsJson: attrsJson ?? this.attrsJson,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lifecycleState.present) {
      map['lifecycle_state'] = Variable<String>(lifecycleState.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (attrsJson.present) {
      map['attrs_json'] = Variable<String>(attrsJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnterprisesCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('lifecycleState: $lifecycleState, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('attrsJson: $attrsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, Activity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enterpriseIdMeta = const VerificationMeta(
    'enterpriseId',
  );
  @override
  late final GeneratedColumn<String> enterpriseId = GeneratedColumn<String>(
    'enterprise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorUserIdMeta = const VerificationMeta(
    'actorUserId',
  );
  @override
  late final GeneratedColumn<String> actorUserId = GeneratedColumn<String>(
    'actor_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _performedByUserIdMeta = const VerificationMeta(
    'performedByUserId',
  );
  @override
  late final GeneratedColumn<String> performedByUserId =
      GeneratedColumn<String>(
        'performed_by_user_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _performedByLabelMeta = const VerificationMeta(
    'performedByLabel',
  );
  @override
  late final GeneratedColumn<String> performedByLabel = GeneratedColumn<String>(
    'performed_by_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weatherMeta = const VerificationMeta(
    'weather',
  );
  @override
  late final GeneratedColumn<String> weather = GeneratedColumn<String>(
    'weather',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _gpsLatMeta = const VerificationMeta('gpsLat');
  @override
  late final GeneratedColumn<double> gpsLat = GeneratedColumn<double>(
    'gps_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpsLngMeta = const VerificationMeta('gpsLng');
  @override
  late final GeneratedColumn<double> gpsLng = GeneratedColumn<double>(
    'gps_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoKeysJsonMeta = const VerificationMeta(
    'photoKeysJson',
  );
  @override
  late final GeneratedColumn<String> photoKeysJson = GeneratedColumn<String>(
    'photo_keys_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _costKoboMeta = const VerificationMeta(
    'costKobo',
  );
  @override
  late final GeneratedColumn<int> costKobo = GeneratedColumn<int>(
    'cost_kobo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _attrsJsonMeta = const VerificationMeta(
    'attrsJson',
  );
  @override
  late final GeneratedColumn<String> attrsJson = GeneratedColumn<String>(
    'attrs_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _approvedAtMeta = const VerificationMeta(
    'approvedAt',
  );
  @override
  late final GeneratedColumn<String> approvedAt = GeneratedColumn<String>(
    'approved_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _approvedByMeta = const VerificationMeta(
    'approvedBy',
  );
  @override
  late final GeneratedColumn<String> approvedBy = GeneratedColumn<String>(
    'approved_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    enterpriseId,
    type,
    actorUserId,
    performedByUserId,
    performedByLabel,
    occurredAt,
    weather,
    gpsLat,
    gpsLng,
    photoKeysJson,
    costKobo,
    notes,
    attrsJson,
    approvedAt,
    approvedBy,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities_activity';
  @override
  VerificationContext validateIntegrity(
    Insertable<Activity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('enterprise_id')) {
      context.handle(
        _enterpriseIdMeta,
        enterpriseId.isAcceptableOrUnknown(
          data['enterprise_id']!,
          _enterpriseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_enterpriseIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('actor_user_id')) {
      context.handle(
        _actorUserIdMeta,
        actorUserId.isAcceptableOrUnknown(
          data['actor_user_id']!,
          _actorUserIdMeta,
        ),
      );
    }
    if (data.containsKey('performed_by_user_id')) {
      context.handle(
        _performedByUserIdMeta,
        performedByUserId.isAcceptableOrUnknown(
          data['performed_by_user_id']!,
          _performedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('performed_by_label')) {
      context.handle(
        _performedByLabelMeta,
        performedByLabel.isAcceptableOrUnknown(
          data['performed_by_label']!,
          _performedByLabelMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('weather')) {
      context.handle(
        _weatherMeta,
        weather.isAcceptableOrUnknown(data['weather']!, _weatherMeta),
      );
    }
    if (data.containsKey('gps_lat')) {
      context.handle(
        _gpsLatMeta,
        gpsLat.isAcceptableOrUnknown(data['gps_lat']!, _gpsLatMeta),
      );
    }
    if (data.containsKey('gps_lng')) {
      context.handle(
        _gpsLngMeta,
        gpsLng.isAcceptableOrUnknown(data['gps_lng']!, _gpsLngMeta),
      );
    }
    if (data.containsKey('photo_keys_json')) {
      context.handle(
        _photoKeysJsonMeta,
        photoKeysJson.isAcceptableOrUnknown(
          data['photo_keys_json']!,
          _photoKeysJsonMeta,
        ),
      );
    }
    if (data.containsKey('cost_kobo')) {
      context.handle(
        _costKoboMeta,
        costKobo.isAcceptableOrUnknown(data['cost_kobo']!, _costKoboMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('attrs_json')) {
      context.handle(
        _attrsJsonMeta,
        attrsJson.isAcceptableOrUnknown(data['attrs_json']!, _attrsJsonMeta),
      );
    }
    if (data.containsKey('approved_at')) {
      context.handle(
        _approvedAtMeta,
        approvedAt.isAcceptableOrUnknown(data['approved_at']!, _approvedAtMeta),
      );
    }
    if (data.containsKey('approved_by')) {
      context.handle(
        _approvedByMeta,
        approvedBy.isAcceptableOrUnknown(data['approved_by']!, _approvedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Activity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Activity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      enterpriseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enterprise_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      actorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_user_id'],
      ),
      performedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_by_user_id'],
      ),
      performedByLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_by_label'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      weather: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather'],
      )!,
      gpsLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_lat'],
      ),
      gpsLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_lng'],
      ),
      photoKeysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_keys_json'],
      )!,
      costKobo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_kobo'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      attrsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attrs_json'],
      )!,
      approvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approved_at'],
      ),
      approvedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approved_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class Activity extends DataClass implements Insertable<Activity> {
  final String id;
  final String tenantId;
  final String enterpriseId;
  final String type;
  final String? actorUserId;
  final String? performedByUserId;
  final String performedByLabel;
  final String occurredAt;
  final String weather;
  final double? gpsLat;
  final double? gpsLng;
  final String photoKeysJson;
  final int costKobo;
  final String notes;
  final String attrsJson;
  final String? approvedAt;
  final String? approvedBy;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Activity({
    required this.id,
    required this.tenantId,
    required this.enterpriseId,
    required this.type,
    this.actorUserId,
    this.performedByUserId,
    required this.performedByLabel,
    required this.occurredAt,
    required this.weather,
    this.gpsLat,
    this.gpsLng,
    required this.photoKeysJson,
    required this.costKobo,
    required this.notes,
    required this.attrsJson,
    this.approvedAt,
    this.approvedBy,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['enterprise_id'] = Variable<String>(enterpriseId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || actorUserId != null) {
      map['actor_user_id'] = Variable<String>(actorUserId);
    }
    if (!nullToAbsent || performedByUserId != null) {
      map['performed_by_user_id'] = Variable<String>(performedByUserId);
    }
    map['performed_by_label'] = Variable<String>(performedByLabel);
    map['occurred_at'] = Variable<String>(occurredAt);
    map['weather'] = Variable<String>(weather);
    if (!nullToAbsent || gpsLat != null) {
      map['gps_lat'] = Variable<double>(gpsLat);
    }
    if (!nullToAbsent || gpsLng != null) {
      map['gps_lng'] = Variable<double>(gpsLng);
    }
    map['photo_keys_json'] = Variable<String>(photoKeysJson);
    map['cost_kobo'] = Variable<int>(costKobo);
    map['notes'] = Variable<String>(notes);
    map['attrs_json'] = Variable<String>(attrsJson);
    if (!nullToAbsent || approvedAt != null) {
      map['approved_at'] = Variable<String>(approvedAt);
    }
    if (!nullToAbsent || approvedBy != null) {
      map['approved_by'] = Variable<String>(approvedBy);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      enterpriseId: Value(enterpriseId),
      type: Value(type),
      actorUserId: actorUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorUserId),
      performedByUserId: performedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(performedByUserId),
      performedByLabel: Value(performedByLabel),
      occurredAt: Value(occurredAt),
      weather: Value(weather),
      gpsLat: gpsLat == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsLat),
      gpsLng: gpsLng == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsLng),
      photoKeysJson: Value(photoKeysJson),
      costKobo: Value(costKobo),
      notes: Value(notes),
      attrsJson: Value(attrsJson),
      approvedAt: approvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedAt),
      approvedBy: approvedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Activity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Activity(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      enterpriseId: serializer.fromJson<String>(json['enterpriseId']),
      type: serializer.fromJson<String>(json['type']),
      actorUserId: serializer.fromJson<String?>(json['actorUserId']),
      performedByUserId: serializer.fromJson<String?>(
        json['performedByUserId'],
      ),
      performedByLabel: serializer.fromJson<String>(json['performedByLabel']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      weather: serializer.fromJson<String>(json['weather']),
      gpsLat: serializer.fromJson<double?>(json['gpsLat']),
      gpsLng: serializer.fromJson<double?>(json['gpsLng']),
      photoKeysJson: serializer.fromJson<String>(json['photoKeysJson']),
      costKobo: serializer.fromJson<int>(json['costKobo']),
      notes: serializer.fromJson<String>(json['notes']),
      attrsJson: serializer.fromJson<String>(json['attrsJson']),
      approvedAt: serializer.fromJson<String?>(json['approvedAt']),
      approvedBy: serializer.fromJson<String?>(json['approvedBy']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'enterpriseId': serializer.toJson<String>(enterpriseId),
      'type': serializer.toJson<String>(type),
      'actorUserId': serializer.toJson<String?>(actorUserId),
      'performedByUserId': serializer.toJson<String?>(performedByUserId),
      'performedByLabel': serializer.toJson<String>(performedByLabel),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'weather': serializer.toJson<String>(weather),
      'gpsLat': serializer.toJson<double?>(gpsLat),
      'gpsLng': serializer.toJson<double?>(gpsLng),
      'photoKeysJson': serializer.toJson<String>(photoKeysJson),
      'costKobo': serializer.toJson<int>(costKobo),
      'notes': serializer.toJson<String>(notes),
      'attrsJson': serializer.toJson<String>(attrsJson),
      'approvedAt': serializer.toJson<String?>(approvedAt),
      'approvedBy': serializer.toJson<String?>(approvedBy),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Activity copyWith({
    String? id,
    String? tenantId,
    String? enterpriseId,
    String? type,
    Value<String?> actorUserId = const Value.absent(),
    Value<String?> performedByUserId = const Value.absent(),
    String? performedByLabel,
    String? occurredAt,
    String? weather,
    Value<double?> gpsLat = const Value.absent(),
    Value<double?> gpsLng = const Value.absent(),
    String? photoKeysJson,
    int? costKobo,
    String? notes,
    String? attrsJson,
    Value<String?> approvedAt = const Value.absent(),
    Value<String?> approvedBy = const Value.absent(),
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Activity(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    enterpriseId: enterpriseId ?? this.enterpriseId,
    type: type ?? this.type,
    actorUserId: actorUserId.present ? actorUserId.value : this.actorUserId,
    performedByUserId: performedByUserId.present
        ? performedByUserId.value
        : this.performedByUserId,
    performedByLabel: performedByLabel ?? this.performedByLabel,
    occurredAt: occurredAt ?? this.occurredAt,
    weather: weather ?? this.weather,
    gpsLat: gpsLat.present ? gpsLat.value : this.gpsLat,
    gpsLng: gpsLng.present ? gpsLng.value : this.gpsLng,
    photoKeysJson: photoKeysJson ?? this.photoKeysJson,
    costKobo: costKobo ?? this.costKobo,
    notes: notes ?? this.notes,
    attrsJson: attrsJson ?? this.attrsJson,
    approvedAt: approvedAt.present ? approvedAt.value : this.approvedAt,
    approvedBy: approvedBy.present ? approvedBy.value : this.approvedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Activity copyWithCompanion(ActivitiesCompanion data) {
    return Activity(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      enterpriseId: data.enterpriseId.present
          ? data.enterpriseId.value
          : this.enterpriseId,
      type: data.type.present ? data.type.value : this.type,
      actorUserId: data.actorUserId.present
          ? data.actorUserId.value
          : this.actorUserId,
      performedByUserId: data.performedByUserId.present
          ? data.performedByUserId.value
          : this.performedByUserId,
      performedByLabel: data.performedByLabel.present
          ? data.performedByLabel.value
          : this.performedByLabel,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      weather: data.weather.present ? data.weather.value : this.weather,
      gpsLat: data.gpsLat.present ? data.gpsLat.value : this.gpsLat,
      gpsLng: data.gpsLng.present ? data.gpsLng.value : this.gpsLng,
      photoKeysJson: data.photoKeysJson.present
          ? data.photoKeysJson.value
          : this.photoKeysJson,
      costKobo: data.costKobo.present ? data.costKobo.value : this.costKobo,
      notes: data.notes.present ? data.notes.value : this.notes,
      attrsJson: data.attrsJson.present ? data.attrsJson.value : this.attrsJson,
      approvedAt: data.approvedAt.present
          ? data.approvedAt.value
          : this.approvedAt,
      approvedBy: data.approvedBy.present
          ? data.approvedBy.value
          : this.approvedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Activity(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('enterpriseId: $enterpriseId, ')
          ..write('type: $type, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('performedByUserId: $performedByUserId, ')
          ..write('performedByLabel: $performedByLabel, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('weather: $weather, ')
          ..write('gpsLat: $gpsLat, ')
          ..write('gpsLng: $gpsLng, ')
          ..write('photoKeysJson: $photoKeysJson, ')
          ..write('costKobo: $costKobo, ')
          ..write('notes: $notes, ')
          ..write('attrsJson: $attrsJson, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('approvedBy: $approvedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    enterpriseId,
    type,
    actorUserId,
    performedByUserId,
    performedByLabel,
    occurredAt,
    weather,
    gpsLat,
    gpsLng,
    photoKeysJson,
    costKobo,
    notes,
    attrsJson,
    approvedAt,
    approvedBy,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Activity &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.enterpriseId == this.enterpriseId &&
          other.type == this.type &&
          other.actorUserId == this.actorUserId &&
          other.performedByUserId == this.performedByUserId &&
          other.performedByLabel == this.performedByLabel &&
          other.occurredAt == this.occurredAt &&
          other.weather == this.weather &&
          other.gpsLat == this.gpsLat &&
          other.gpsLng == this.gpsLng &&
          other.photoKeysJson == this.photoKeysJson &&
          other.costKobo == this.costKobo &&
          other.notes == this.notes &&
          other.attrsJson == this.attrsJson &&
          other.approvedAt == this.approvedAt &&
          other.approvedBy == this.approvedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class ActivitiesCompanion extends UpdateCompanion<Activity> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> enterpriseId;
  final Value<String> type;
  final Value<String?> actorUserId;
  final Value<String?> performedByUserId;
  final Value<String> performedByLabel;
  final Value<String> occurredAt;
  final Value<String> weather;
  final Value<double?> gpsLat;
  final Value<double?> gpsLng;
  final Value<String> photoKeysJson;
  final Value<int> costKobo;
  final Value<String> notes;
  final Value<String> attrsJson;
  final Value<String?> approvedAt;
  final Value<String?> approvedBy;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.enterpriseId = const Value.absent(),
    this.type = const Value.absent(),
    this.actorUserId = const Value.absent(),
    this.performedByUserId = const Value.absent(),
    this.performedByLabel = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.weather = const Value.absent(),
    this.gpsLat = const Value.absent(),
    this.gpsLng = const Value.absent(),
    this.photoKeysJson = const Value.absent(),
    this.costKobo = const Value.absent(),
    this.notes = const Value.absent(),
    this.attrsJson = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.approvedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    required String id,
    required String tenantId,
    required String enterpriseId,
    required String type,
    this.actorUserId = const Value.absent(),
    this.performedByUserId = const Value.absent(),
    this.performedByLabel = const Value.absent(),
    required String occurredAt,
    this.weather = const Value.absent(),
    this.gpsLat = const Value.absent(),
    this.gpsLng = const Value.absent(),
    this.photoKeysJson = const Value.absent(),
    this.costKobo = const Value.absent(),
    this.notes = const Value.absent(),
    this.attrsJson = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.approvedBy = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       enterpriseId = Value(enterpriseId),
       type = Value(type),
       occurredAt = Value(occurredAt),
       updatedAt = Value(updatedAt);
  static Insertable<Activity> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? enterpriseId,
    Expression<String>? type,
    Expression<String>? actorUserId,
    Expression<String>? performedByUserId,
    Expression<String>? performedByLabel,
    Expression<String>? occurredAt,
    Expression<String>? weather,
    Expression<double>? gpsLat,
    Expression<double>? gpsLng,
    Expression<String>? photoKeysJson,
    Expression<int>? costKobo,
    Expression<String>? notes,
    Expression<String>? attrsJson,
    Expression<String>? approvedAt,
    Expression<String>? approvedBy,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (enterpriseId != null) 'enterprise_id': enterpriseId,
      if (type != null) 'type': type,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      if (performedByUserId != null) 'performed_by_user_id': performedByUserId,
      if (performedByLabel != null) 'performed_by_label': performedByLabel,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (weather != null) 'weather': weather,
      if (gpsLat != null) 'gps_lat': gpsLat,
      if (gpsLng != null) 'gps_lng': gpsLng,
      if (photoKeysJson != null) 'photo_keys_json': photoKeysJson,
      if (costKobo != null) 'cost_kobo': costKobo,
      if (notes != null) 'notes': notes,
      if (attrsJson != null) 'attrs_json': attrsJson,
      if (approvedAt != null) 'approved_at': approvedAt,
      if (approvedBy != null) 'approved_by': approvedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? enterpriseId,
    Value<String>? type,
    Value<String?>? actorUserId,
    Value<String?>? performedByUserId,
    Value<String>? performedByLabel,
    Value<String>? occurredAt,
    Value<String>? weather,
    Value<double?>? gpsLat,
    Value<double?>? gpsLng,
    Value<String>? photoKeysJson,
    Value<int>? costKobo,
    Value<String>? notes,
    Value<String>? attrsJson,
    Value<String?>? approvedAt,
    Value<String?>? approvedBy,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      enterpriseId: enterpriseId ?? this.enterpriseId,
      type: type ?? this.type,
      actorUserId: actorUserId ?? this.actorUserId,
      performedByUserId: performedByUserId ?? this.performedByUserId,
      performedByLabel: performedByLabel ?? this.performedByLabel,
      occurredAt: occurredAt ?? this.occurredAt,
      weather: weather ?? this.weather,
      gpsLat: gpsLat ?? this.gpsLat,
      gpsLng: gpsLng ?? this.gpsLng,
      photoKeysJson: photoKeysJson ?? this.photoKeysJson,
      costKobo: costKobo ?? this.costKobo,
      notes: notes ?? this.notes,
      attrsJson: attrsJson ?? this.attrsJson,
      approvedAt: approvedAt ?? this.approvedAt,
      approvedBy: approvedBy ?? this.approvedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (enterpriseId.present) {
      map['enterprise_id'] = Variable<String>(enterpriseId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (actorUserId.present) {
      map['actor_user_id'] = Variable<String>(actorUserId.value);
    }
    if (performedByUserId.present) {
      map['performed_by_user_id'] = Variable<String>(performedByUserId.value);
    }
    if (performedByLabel.present) {
      map['performed_by_label'] = Variable<String>(performedByLabel.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (weather.present) {
      map['weather'] = Variable<String>(weather.value);
    }
    if (gpsLat.present) {
      map['gps_lat'] = Variable<double>(gpsLat.value);
    }
    if (gpsLng.present) {
      map['gps_lng'] = Variable<double>(gpsLng.value);
    }
    if (photoKeysJson.present) {
      map['photo_keys_json'] = Variable<String>(photoKeysJson.value);
    }
    if (costKobo.present) {
      map['cost_kobo'] = Variable<int>(costKobo.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (attrsJson.present) {
      map['attrs_json'] = Variable<String>(attrsJson.value);
    }
    if (approvedAt.present) {
      map['approved_at'] = Variable<String>(approvedAt.value);
    }
    if (approvedBy.present) {
      map['approved_by'] = Variable<String>(approvedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('enterpriseId: $enterpriseId, ')
          ..write('type: $type, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('performedByUserId: $performedByUserId, ')
          ..write('performedByLabel: $performedByLabel, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('weather: $weather, ')
          ..write('gpsLat: $gpsLat, ')
          ..write('gpsLng: $gpsLng, ')
          ..write('photoKeysJson: $photoKeysJson, ')
          ..write('costKobo: $costKobo, ')
          ..write('notes: $notes, ')
          ..write('attrsJson: $attrsJson, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('approvedBy: $approvedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoresTable extends Stores with TableInfo<$StoresTable, Store> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationNoteMeta = const VerificationMeta(
    'locationNote',
  );
  @override
  late final GeneratedColumn<String> locationNote = GeneratedColumn<String>(
    'location_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    farmId,
    name,
    locationNote,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_store';
  @override
  VerificationContext validateIntegrity(
    Insertable<Store> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('location_note')) {
      context.handle(
        _locationNoteMeta,
        locationNote.isAcceptableOrUnknown(
          data['location_note']!,
          _locationNoteMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Store map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Store(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      locationNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_note'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $StoresTable createAlias(String alias) {
    return $StoresTable(attachedDatabase, alias);
  }
}

class Store extends DataClass implements Insertable<Store> {
  final String id;
  final String tenantId;
  final String farmId;
  final String name;
  final String locationNote;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Store({
    required this.id,
    required this.tenantId,
    required this.farmId,
    required this.name,
    required this.locationNote,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['farm_id'] = Variable<String>(farmId);
    map['name'] = Variable<String>(name);
    map['location_note'] = Variable<String>(locationNote);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      farmId: Value(farmId),
      name: Value(name),
      locationNote: Value(locationNote),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Store.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Store(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      farmId: serializer.fromJson<String>(json['farmId']),
      name: serializer.fromJson<String>(json['name']),
      locationNote: serializer.fromJson<String>(json['locationNote']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'farmId': serializer.toJson<String>(farmId),
      'name': serializer.toJson<String>(name),
      'locationNote': serializer.toJson<String>(locationNote),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Store copyWith({
    String? id,
    String? tenantId,
    String? farmId,
    String? name,
    String? locationNote,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Store(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    farmId: farmId ?? this.farmId,
    name: name ?? this.name,
    locationNote: locationNote ?? this.locationNote,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Store copyWithCompanion(StoresCompanion data) {
    return Store(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      name: data.name.present ? data.name.value : this.name,
      locationNote: data.locationNote.present
          ? data.locationNote.value
          : this.locationNote,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Store(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('name: $name, ')
          ..write('locationNote: $locationNote, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    farmId,
    name,
    locationNote,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Store &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.farmId == this.farmId &&
          other.name == this.name &&
          other.locationNote == this.locationNote &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class StoresCompanion extends UpdateCompanion<Store> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> farmId;
  final Value<String> name;
  final Value<String> locationNote;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.farmId = const Value.absent(),
    this.name = const Value.absent(),
    this.locationNote = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoresCompanion.insert({
    required String id,
    required String tenantId,
    required String farmId,
    required String name,
    this.locationNote = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       farmId = Value(farmId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<Store> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? farmId,
    Expression<String>? name,
    Expression<String>? locationNote,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (farmId != null) 'farm_id': farmId,
      if (name != null) 'name': name,
      if (locationNote != null) 'location_note': locationNote,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoresCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? farmId,
    Value<String>? name,
    Value<String>? locationNote,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      farmId: farmId ?? this.farmId,
      name: name ?? this.name,
      locationNote: locationNote ?? this.locationNote,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (locationNote.present) {
      map['location_note'] = Variable<String>(locationNote.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('name: $name, ')
          ..write('locationNote: $locationNote, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryItemsTable extends InventoryItems
    with TableInfo<$InventoryItemsTable, InventoryItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unit'),
  );
  static const VerificationMeta _valuationMethodMeta = const VerificationMeta(
    'valuationMethod',
  );
  @override
  late final GeneratedColumn<String> valuationMethod = GeneratedColumn<String>(
    'valuation_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('weighted_avg'),
  );
  static const VerificationMeta _reorderLevelMeta = const VerificationMeta(
    'reorderLevel',
  );
  @override
  late final GeneratedColumn<double> reorderLevel = GeneratedColumn<double>(
    'reorder_level',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _onHandMeta = const VerificationMeta('onHand');
  @override
  late final GeneratedColumn<double> onHand = GeneratedColumn<double>(
    'on_hand',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _valueKoboMeta = const VerificationMeta(
    'valueKobo',
  );
  @override
  late final GeneratedColumn<int> valueKobo = GeneratedColumn<int>(
    'value_kobo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    farmId,
    name,
    category,
    unit,
    valuationMethod,
    reorderLevel,
    sku,
    onHand,
    valueKobo,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_inventoryitem';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('valuation_method')) {
      context.handle(
        _valuationMethodMeta,
        valuationMethod.isAcceptableOrUnknown(
          data['valuation_method']!,
          _valuationMethodMeta,
        ),
      );
    }
    if (data.containsKey('reorder_level')) {
      context.handle(
        _reorderLevelMeta,
        reorderLevel.isAcceptableOrUnknown(
          data['reorder_level']!,
          _reorderLevelMeta,
        ),
      );
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    }
    if (data.containsKey('on_hand')) {
      context.handle(
        _onHandMeta,
        onHand.isAcceptableOrUnknown(data['on_hand']!, _onHandMeta),
      );
    }
    if (data.containsKey('value_kobo')) {
      context.handle(
        _valueKoboMeta,
        valueKobo.isAcceptableOrUnknown(data['value_kobo']!, _valueKoboMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      valuationMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valuation_method'],
      )!,
      reorderLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reorder_level'],
      )!,
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      )!,
      onHand: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}on_hand'],
      )!,
      valueKobo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_kobo'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $InventoryItemsTable createAlias(String alias) {
    return $InventoryItemsTable(attachedDatabase, alias);
  }
}

class InventoryItem extends DataClass implements Insertable<InventoryItem> {
  final String id;
  final String tenantId;
  final String farmId;
  final String name;
  final String category;
  final String unit;
  final String valuationMethod;
  final double reorderLevel;
  final String sku;
  final double onHand;
  final int valueKobo;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const InventoryItem({
    required this.id,
    required this.tenantId,
    required this.farmId,
    required this.name,
    required this.category,
    required this.unit,
    required this.valuationMethod,
    required this.reorderLevel,
    required this.sku,
    required this.onHand,
    required this.valueKobo,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['farm_id'] = Variable<String>(farmId);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['unit'] = Variable<String>(unit);
    map['valuation_method'] = Variable<String>(valuationMethod);
    map['reorder_level'] = Variable<double>(reorderLevel);
    map['sku'] = Variable<String>(sku);
    map['on_hand'] = Variable<double>(onHand);
    map['value_kobo'] = Variable<int>(valueKobo);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  InventoryItemsCompanion toCompanion(bool nullToAbsent) {
    return InventoryItemsCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      farmId: Value(farmId),
      name: Value(name),
      category: Value(category),
      unit: Value(unit),
      valuationMethod: Value(valuationMethod),
      reorderLevel: Value(reorderLevel),
      sku: Value(sku),
      onHand: Value(onHand),
      valueKobo: Value(valueKobo),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory InventoryItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryItem(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      farmId: serializer.fromJson<String>(json['farmId']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      unit: serializer.fromJson<String>(json['unit']),
      valuationMethod: serializer.fromJson<String>(json['valuationMethod']),
      reorderLevel: serializer.fromJson<double>(json['reorderLevel']),
      sku: serializer.fromJson<String>(json['sku']),
      onHand: serializer.fromJson<double>(json['onHand']),
      valueKobo: serializer.fromJson<int>(json['valueKobo']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'farmId': serializer.toJson<String>(farmId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'unit': serializer.toJson<String>(unit),
      'valuationMethod': serializer.toJson<String>(valuationMethod),
      'reorderLevel': serializer.toJson<double>(reorderLevel),
      'sku': serializer.toJson<String>(sku),
      'onHand': serializer.toJson<double>(onHand),
      'valueKobo': serializer.toJson<int>(valueKobo),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  InventoryItem copyWith({
    String? id,
    String? tenantId,
    String? farmId,
    String? name,
    String? category,
    String? unit,
    String? valuationMethod,
    double? reorderLevel,
    String? sku,
    double? onHand,
    int? valueKobo,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => InventoryItem(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    farmId: farmId ?? this.farmId,
    name: name ?? this.name,
    category: category ?? this.category,
    unit: unit ?? this.unit,
    valuationMethod: valuationMethod ?? this.valuationMethod,
    reorderLevel: reorderLevel ?? this.reorderLevel,
    sku: sku ?? this.sku,
    onHand: onHand ?? this.onHand,
    valueKobo: valueKobo ?? this.valueKobo,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  InventoryItem copyWithCompanion(InventoryItemsCompanion data) {
    return InventoryItem(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      unit: data.unit.present ? data.unit.value : this.unit,
      valuationMethod: data.valuationMethod.present
          ? data.valuationMethod.value
          : this.valuationMethod,
      reorderLevel: data.reorderLevel.present
          ? data.reorderLevel.value
          : this.reorderLevel,
      sku: data.sku.present ? data.sku.value : this.sku,
      onHand: data.onHand.present ? data.onHand.value : this.onHand,
      valueKobo: data.valueKobo.present ? data.valueKobo.value : this.valueKobo,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryItem(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('unit: $unit, ')
          ..write('valuationMethod: $valuationMethod, ')
          ..write('reorderLevel: $reorderLevel, ')
          ..write('sku: $sku, ')
          ..write('onHand: $onHand, ')
          ..write('valueKobo: $valueKobo, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    farmId,
    name,
    category,
    unit,
    valuationMethod,
    reorderLevel,
    sku,
    onHand,
    valueKobo,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryItem &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.farmId == this.farmId &&
          other.name == this.name &&
          other.category == this.category &&
          other.unit == this.unit &&
          other.valuationMethod == this.valuationMethod &&
          other.reorderLevel == this.reorderLevel &&
          other.sku == this.sku &&
          other.onHand == this.onHand &&
          other.valueKobo == this.valueKobo &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class InventoryItemsCompanion extends UpdateCompanion<InventoryItem> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> farmId;
  final Value<String> name;
  final Value<String> category;
  final Value<String> unit;
  final Value<String> valuationMethod;
  final Value<double> reorderLevel;
  final Value<String> sku;
  final Value<double> onHand;
  final Value<int> valueKobo;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const InventoryItemsCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.farmId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.unit = const Value.absent(),
    this.valuationMethod = const Value.absent(),
    this.reorderLevel = const Value.absent(),
    this.sku = const Value.absent(),
    this.onHand = const Value.absent(),
    this.valueKobo = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryItemsCompanion.insert({
    required String id,
    required String tenantId,
    required String farmId,
    required String name,
    this.category = const Value.absent(),
    this.unit = const Value.absent(),
    this.valuationMethod = const Value.absent(),
    this.reorderLevel = const Value.absent(),
    this.sku = const Value.absent(),
    this.onHand = const Value.absent(),
    this.valueKobo = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       farmId = Value(farmId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<InventoryItem> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? farmId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? unit,
    Expression<String>? valuationMethod,
    Expression<double>? reorderLevel,
    Expression<String>? sku,
    Expression<double>? onHand,
    Expression<int>? valueKobo,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (farmId != null) 'farm_id': farmId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (unit != null) 'unit': unit,
      if (valuationMethod != null) 'valuation_method': valuationMethod,
      if (reorderLevel != null) 'reorder_level': reorderLevel,
      if (sku != null) 'sku': sku,
      if (onHand != null) 'on_hand': onHand,
      if (valueKobo != null) 'value_kobo': valueKobo,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? farmId,
    Value<String>? name,
    Value<String>? category,
    Value<String>? unit,
    Value<String>? valuationMethod,
    Value<double>? reorderLevel,
    Value<String>? sku,
    Value<double>? onHand,
    Value<int>? valueKobo,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return InventoryItemsCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      farmId: farmId ?? this.farmId,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      valuationMethod: valuationMethod ?? this.valuationMethod,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      sku: sku ?? this.sku,
      onHand: onHand ?? this.onHand,
      valueKobo: valueKobo ?? this.valueKobo,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (valuationMethod.present) {
      map['valuation_method'] = Variable<String>(valuationMethod.value);
    }
    if (reorderLevel.present) {
      map['reorder_level'] = Variable<double>(reorderLevel.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (onHand.present) {
      map['on_hand'] = Variable<double>(onHand.value);
    }
    if (valueKobo.present) {
      map['value_kobo'] = Variable<int>(valueKobo.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryItemsCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('unit: $unit, ')
          ..write('valuationMethod: $valuationMethod, ')
          ..write('reorderLevel: $reorderLevel, ')
          ..write('sku: $sku, ')
          ..write('onHand: $onHand, ')
          ..write('valueKobo: $valueKobo, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryMovementsTable extends InventoryMovements
    with TableInfo<$InventoryMovementsTable, InventoryMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostKoboMeta = const VerificationMeta(
    'unitCostKobo',
  );
  @override
  late final GeneratedColumn<int> unitCostKobo = GeneratedColumn<int>(
    'unit_cost_kobo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _refActivityIdMeta = const VerificationMeta(
    'refActivityId',
  );
  @override
  late final GeneratedColumn<String> refActivityId = GeneratedColumn<String>(
    'ref_activity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transferPairIdMeta = const VerificationMeta(
    'transferPairId',
  );
  @override
  late final GeneratedColumn<String> transferPairId = GeneratedColumn<String>(
    'transfer_pair_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    itemId,
    storeId,
    op,
    qty,
    unitCostKobo,
    refActivityId,
    transferPairId,
    notes,
    occurredAt,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_inventorymovement';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    if (data.containsKey('unit_cost_kobo')) {
      context.handle(
        _unitCostKoboMeta,
        unitCostKobo.isAcceptableOrUnknown(
          data['unit_cost_kobo']!,
          _unitCostKoboMeta,
        ),
      );
    }
    if (data.containsKey('ref_activity_id')) {
      context.handle(
        _refActivityIdMeta,
        refActivityId.isAcceptableOrUnknown(
          data['ref_activity_id']!,
          _refActivityIdMeta,
        ),
      );
    }
    if (data.containsKey('transfer_pair_id')) {
      context.handle(
        _transferPairIdMeta,
        transferPairId.isAcceptableOrUnknown(
          data['transfer_pair_id']!,
          _transferPairIdMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      )!,
      unitCostKobo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_kobo'],
      )!,
      refActivityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_activity_id'],
      ),
      transferPairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transfer_pair_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $InventoryMovementsTable createAlias(String alias) {
    return $InventoryMovementsTable(attachedDatabase, alias);
  }
}

class InventoryMovement extends DataClass
    implements Insertable<InventoryMovement> {
  final String id;
  final String tenantId;
  final String itemId;
  final String storeId;
  final String op;
  final double qty;
  final int unitCostKobo;
  final String? refActivityId;
  final String? transferPairId;
  final String notes;
  final String occurredAt;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const InventoryMovement({
    required this.id,
    required this.tenantId,
    required this.itemId,
    required this.storeId,
    required this.op,
    required this.qty,
    required this.unitCostKobo,
    this.refActivityId,
    this.transferPairId,
    required this.notes,
    required this.occurredAt,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['item_id'] = Variable<String>(itemId);
    map['store_id'] = Variable<String>(storeId);
    map['op'] = Variable<String>(op);
    map['qty'] = Variable<double>(qty);
    map['unit_cost_kobo'] = Variable<int>(unitCostKobo);
    if (!nullToAbsent || refActivityId != null) {
      map['ref_activity_id'] = Variable<String>(refActivityId);
    }
    if (!nullToAbsent || transferPairId != null) {
      map['transfer_pair_id'] = Variable<String>(transferPairId);
    }
    map['notes'] = Variable<String>(notes);
    map['occurred_at'] = Variable<String>(occurredAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  InventoryMovementsCompanion toCompanion(bool nullToAbsent) {
    return InventoryMovementsCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      itemId: Value(itemId),
      storeId: Value(storeId),
      op: Value(op),
      qty: Value(qty),
      unitCostKobo: Value(unitCostKobo),
      refActivityId: refActivityId == null && nullToAbsent
          ? const Value.absent()
          : Value(refActivityId),
      transferPairId: transferPairId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferPairId),
      notes: Value(notes),
      occurredAt: Value(occurredAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory InventoryMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryMovement(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      storeId: serializer.fromJson<String>(json['storeId']),
      op: serializer.fromJson<String>(json['op']),
      qty: serializer.fromJson<double>(json['qty']),
      unitCostKobo: serializer.fromJson<int>(json['unitCostKobo']),
      refActivityId: serializer.fromJson<String?>(json['refActivityId']),
      transferPairId: serializer.fromJson<String?>(json['transferPairId']),
      notes: serializer.fromJson<String>(json['notes']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'itemId': serializer.toJson<String>(itemId),
      'storeId': serializer.toJson<String>(storeId),
      'op': serializer.toJson<String>(op),
      'qty': serializer.toJson<double>(qty),
      'unitCostKobo': serializer.toJson<int>(unitCostKobo),
      'refActivityId': serializer.toJson<String?>(refActivityId),
      'transferPairId': serializer.toJson<String?>(transferPairId),
      'notes': serializer.toJson<String>(notes),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  InventoryMovement copyWith({
    String? id,
    String? tenantId,
    String? itemId,
    String? storeId,
    String? op,
    double? qty,
    int? unitCostKobo,
    Value<String?> refActivityId = const Value.absent(),
    Value<String?> transferPairId = const Value.absent(),
    String? notes,
    String? occurredAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => InventoryMovement(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    itemId: itemId ?? this.itemId,
    storeId: storeId ?? this.storeId,
    op: op ?? this.op,
    qty: qty ?? this.qty,
    unitCostKobo: unitCostKobo ?? this.unitCostKobo,
    refActivityId: refActivityId.present
        ? refActivityId.value
        : this.refActivityId,
    transferPairId: transferPairId.present
        ? transferPairId.value
        : this.transferPairId,
    notes: notes ?? this.notes,
    occurredAt: occurredAt ?? this.occurredAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  InventoryMovement copyWithCompanion(InventoryMovementsCompanion data) {
    return InventoryMovement(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      op: data.op.present ? data.op.value : this.op,
      qty: data.qty.present ? data.qty.value : this.qty,
      unitCostKobo: data.unitCostKobo.present
          ? data.unitCostKobo.value
          : this.unitCostKobo,
      refActivityId: data.refActivityId.present
          ? data.refActivityId.value
          : this.refActivityId,
      transferPairId: data.transferPairId.present
          ? data.transferPairId.value
          : this.transferPairId,
      notes: data.notes.present ? data.notes.value : this.notes,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMovement(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('itemId: $itemId, ')
          ..write('storeId: $storeId, ')
          ..write('op: $op, ')
          ..write('qty: $qty, ')
          ..write('unitCostKobo: $unitCostKobo, ')
          ..write('refActivityId: $refActivityId, ')
          ..write('transferPairId: $transferPairId, ')
          ..write('notes: $notes, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    itemId,
    storeId,
    op,
    qty,
    unitCostKobo,
    refActivityId,
    transferPairId,
    notes,
    occurredAt,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryMovement &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.itemId == this.itemId &&
          other.storeId == this.storeId &&
          other.op == this.op &&
          other.qty == this.qty &&
          other.unitCostKobo == this.unitCostKobo &&
          other.refActivityId == this.refActivityId &&
          other.transferPairId == this.transferPairId &&
          other.notes == this.notes &&
          other.occurredAt == this.occurredAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class InventoryMovementsCompanion extends UpdateCompanion<InventoryMovement> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> itemId;
  final Value<String> storeId;
  final Value<String> op;
  final Value<double> qty;
  final Value<int> unitCostKobo;
  final Value<String?> refActivityId;
  final Value<String?> transferPairId;
  final Value<String> notes;
  final Value<String> occurredAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const InventoryMovementsCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.storeId = const Value.absent(),
    this.op = const Value.absent(),
    this.qty = const Value.absent(),
    this.unitCostKobo = const Value.absent(),
    this.refActivityId = const Value.absent(),
    this.transferPairId = const Value.absent(),
    this.notes = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryMovementsCompanion.insert({
    required String id,
    required String tenantId,
    required String itemId,
    required String storeId,
    required String op,
    required double qty,
    this.unitCostKobo = const Value.absent(),
    this.refActivityId = const Value.absent(),
    this.transferPairId = const Value.absent(),
    this.notes = const Value.absent(),
    required String occurredAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       itemId = Value(itemId),
       storeId = Value(storeId),
       op = Value(op),
       qty = Value(qty),
       occurredAt = Value(occurredAt),
       updatedAt = Value(updatedAt);
  static Insertable<InventoryMovement> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? itemId,
    Expression<String>? storeId,
    Expression<String>? op,
    Expression<double>? qty,
    Expression<int>? unitCostKobo,
    Expression<String>? refActivityId,
    Expression<String>? transferPairId,
    Expression<String>? notes,
    Expression<String>? occurredAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (itemId != null) 'item_id': itemId,
      if (storeId != null) 'store_id': storeId,
      if (op != null) 'op': op,
      if (qty != null) 'qty': qty,
      if (unitCostKobo != null) 'unit_cost_kobo': unitCostKobo,
      if (refActivityId != null) 'ref_activity_id': refActivityId,
      if (transferPairId != null) 'transfer_pair_id': transferPairId,
      if (notes != null) 'notes': notes,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? itemId,
    Value<String>? storeId,
    Value<String>? op,
    Value<double>? qty,
    Value<int>? unitCostKobo,
    Value<String?>? refActivityId,
    Value<String?>? transferPairId,
    Value<String>? notes,
    Value<String>? occurredAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return InventoryMovementsCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      itemId: itemId ?? this.itemId,
      storeId: storeId ?? this.storeId,
      op: op ?? this.op,
      qty: qty ?? this.qty,
      unitCostKobo: unitCostKobo ?? this.unitCostKobo,
      refActivityId: refActivityId ?? this.refActivityId,
      transferPairId: transferPairId ?? this.transferPairId,
      notes: notes ?? this.notes,
      occurredAt: occurredAt ?? this.occurredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (unitCostKobo.present) {
      map['unit_cost_kobo'] = Variable<int>(unitCostKobo.value);
    }
    if (refActivityId.present) {
      map['ref_activity_id'] = Variable<String>(refActivityId.value);
    }
    if (transferPairId.present) {
      map['transfer_pair_id'] = Variable<String>(transferPairId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMovementsCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('itemId: $itemId, ')
          ..write('storeId: $storeId, ')
          ..write('op: $op, ')
          ..write('qty: $qty, ')
          ..write('unitCostKobo: $unitCostKobo, ')
          ..write('refActivityId: $refActivityId, ')
          ..write('transferPairId: $transferPairId, ')
          ..write('notes: $notes, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cash'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingBalanceKoboMeta =
      const VerificationMeta('openingBalanceKobo');
  @override
  late final GeneratedColumn<int> openingBalanceKobo = GeneratedColumn<int>(
    'opening_balance_kobo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('NGN'),
  );
  static const VerificationMeta _balanceKoboMeta = const VerificationMeta(
    'balanceKobo',
  );
  @override
  late final GeneratedColumn<int> balanceKobo = GeneratedColumn<int>(
    'balance_kobo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    farmId,
    type,
    name,
    openingBalanceKobo,
    currency,
    balanceKobo,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'finance_account';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('opening_balance_kobo')) {
      context.handle(
        _openingBalanceKoboMeta,
        openingBalanceKobo.isAcceptableOrUnknown(
          data['opening_balance_kobo']!,
          _openingBalanceKoboMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('balance_kobo')) {
      context.handle(
        _balanceKoboMeta,
        balanceKobo.isAcceptableOrUnknown(
          data['balance_kobo']!,
          _balanceKoboMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      openingBalanceKobo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_balance_kobo'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      balanceKobo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_kobo'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String tenantId;
  final String farmId;
  final String type;
  final String name;
  final int openingBalanceKobo;
  final String currency;
  final int balanceKobo;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Account({
    required this.id,
    required this.tenantId,
    required this.farmId,
    required this.type,
    required this.name,
    required this.openingBalanceKobo,
    required this.currency,
    required this.balanceKobo,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['farm_id'] = Variable<String>(farmId);
    map['type'] = Variable<String>(type);
    map['name'] = Variable<String>(name);
    map['opening_balance_kobo'] = Variable<int>(openingBalanceKobo);
    map['currency'] = Variable<String>(currency);
    map['balance_kobo'] = Variable<int>(balanceKobo);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      farmId: Value(farmId),
      type: Value(type),
      name: Value(name),
      openingBalanceKobo: Value(openingBalanceKobo),
      currency: Value(currency),
      balanceKobo: Value(balanceKobo),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      farmId: serializer.fromJson<String>(json['farmId']),
      type: serializer.fromJson<String>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      openingBalanceKobo: serializer.fromJson<int>(json['openingBalanceKobo']),
      currency: serializer.fromJson<String>(json['currency']),
      balanceKobo: serializer.fromJson<int>(json['balanceKobo']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'farmId': serializer.toJson<String>(farmId),
      'type': serializer.toJson<String>(type),
      'name': serializer.toJson<String>(name),
      'openingBalanceKobo': serializer.toJson<int>(openingBalanceKobo),
      'currency': serializer.toJson<String>(currency),
      'balanceKobo': serializer.toJson<int>(balanceKobo),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Account copyWith({
    String? id,
    String? tenantId,
    String? farmId,
    String? type,
    String? name,
    int? openingBalanceKobo,
    String? currency,
    int? balanceKobo,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Account(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    farmId: farmId ?? this.farmId,
    type: type ?? this.type,
    name: name ?? this.name,
    openingBalanceKobo: openingBalanceKobo ?? this.openingBalanceKobo,
    currency: currency ?? this.currency,
    balanceKobo: balanceKobo ?? this.balanceKobo,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      openingBalanceKobo: data.openingBalanceKobo.present
          ? data.openingBalanceKobo.value
          : this.openingBalanceKobo,
      currency: data.currency.present ? data.currency.value : this.currency,
      balanceKobo: data.balanceKobo.present
          ? data.balanceKobo.value
          : this.balanceKobo,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('openingBalanceKobo: $openingBalanceKobo, ')
          ..write('currency: $currency, ')
          ..write('balanceKobo: $balanceKobo, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    farmId,
    type,
    name,
    openingBalanceKobo,
    currency,
    balanceKobo,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.farmId == this.farmId &&
          other.type == this.type &&
          other.name == this.name &&
          other.openingBalanceKobo == this.openingBalanceKobo &&
          other.currency == this.currency &&
          other.balanceKobo == this.balanceKobo &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> farmId;
  final Value<String> type;
  final Value<String> name;
  final Value<int> openingBalanceKobo;
  final Value<String> currency;
  final Value<int> balanceKobo;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.farmId = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.openingBalanceKobo = const Value.absent(),
    this.currency = const Value.absent(),
    this.balanceKobo = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String tenantId,
    required String farmId,
    this.type = const Value.absent(),
    required String name,
    this.openingBalanceKobo = const Value.absent(),
    this.currency = const Value.absent(),
    this.balanceKobo = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       farmId = Value(farmId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? farmId,
    Expression<String>? type,
    Expression<String>? name,
    Expression<int>? openingBalanceKobo,
    Expression<String>? currency,
    Expression<int>? balanceKobo,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (farmId != null) 'farm_id': farmId,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (openingBalanceKobo != null)
        'opening_balance_kobo': openingBalanceKobo,
      if (currency != null) 'currency': currency,
      if (balanceKobo != null) 'balance_kobo': balanceKobo,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? farmId,
    Value<String>? type,
    Value<String>? name,
    Value<int>? openingBalanceKobo,
    Value<String>? currency,
    Value<int>? balanceKobo,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      farmId: farmId ?? this.farmId,
      type: type ?? this.type,
      name: name ?? this.name,
      openingBalanceKobo: openingBalanceKobo ?? this.openingBalanceKobo,
      currency: currency ?? this.currency,
      balanceKobo: balanceKobo ?? this.balanceKobo,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (openingBalanceKobo.present) {
      map['opening_balance_kobo'] = Variable<int>(openingBalanceKobo.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (balanceKobo.present) {
      map['balance_kobo'] = Variable<int>(balanceKobo.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('openingBalanceKobo: $openingBalanceKobo, ')
          ..write('currency: $currency, ')
          ..write('balanceKobo: $balanceKobo, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountKoboMeta = const VerificationMeta(
    'amountKobo',
  );
  @override
  late final GeneratedColumn<int> amountKobo = GeneratedColumn<int>(
    'amount_kobo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partyIdMeta = const VerificationMeta(
    'partyId',
  );
  @override
  late final GeneratedColumn<String> partyId = GeneratedColumn<String>(
    'party_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enterpriseIdMeta = const VerificationMeta(
    'enterpriseId',
  );
  @override
  late final GeneratedColumn<String> enterpriseId = GeneratedColumn<String>(
    'enterprise_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enterpriseNameMeta = const VerificationMeta(
    'enterpriseName',
  );
  @override
  late final GeneratedColumn<String> enterpriseName = GeneratedColumn<String>(
    'enterprise_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refInventoryMovementIdMeta =
      const VerificationMeta('refInventoryMovementId');
  @override
  late final GeneratedColumn<String> refInventoryMovementId =
      GeneratedColumn<String>(
        'ref_inventory_movement_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _receiptKeyMeta = const VerificationMeta(
    'receiptKey',
  );
  @override
  late final GeneratedColumn<String> receiptKey = GeneratedColumn<String>(
    'receipt_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _postedAtMeta = const VerificationMeta(
    'postedAt',
  );
  @override
  late final GeneratedColumn<String> postedAt = GeneratedColumn<String>(
    'posted_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reversalOfIdMeta = const VerificationMeta(
    'reversalOfId',
  );
  @override
  late final GeneratedColumn<String> reversalOfId = GeneratedColumn<String>(
    'reversal_of_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transferPairIdMeta = const VerificationMeta(
    'transferPairId',
  );
  @override
  late final GeneratedColumn<String> transferPairId = GeneratedColumn<String>(
    'transfer_pair_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _editCountMeta = const VerificationMeta(
    'editCount',
  );
  @override
  late final GeneratedColumn<int> editCount = GeneratedColumn<int>(
    'edit_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    farmId,
    accountId,
    kind,
    amountKobo,
    partyId,
    enterpriseId,
    enterpriseName,
    activityId,
    refInventoryMovementId,
    receiptKey,
    postedAt,
    reversalOfId,
    transferPairId,
    description,
    editCount,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'finance_transaction';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_kobo')) {
      context.handle(
        _amountKoboMeta,
        amountKobo.isAcceptableOrUnknown(data['amount_kobo']!, _amountKoboMeta),
      );
    } else if (isInserting) {
      context.missing(_amountKoboMeta);
    }
    if (data.containsKey('party_id')) {
      context.handle(
        _partyIdMeta,
        partyId.isAcceptableOrUnknown(data['party_id']!, _partyIdMeta),
      );
    }
    if (data.containsKey('enterprise_id')) {
      context.handle(
        _enterpriseIdMeta,
        enterpriseId.isAcceptableOrUnknown(
          data['enterprise_id']!,
          _enterpriseIdMeta,
        ),
      );
    }
    if (data.containsKey('enterprise_name')) {
      context.handle(
        _enterpriseNameMeta,
        enterpriseName.isAcceptableOrUnknown(
          data['enterprise_name']!,
          _enterpriseNameMeta,
        ),
      );
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    }
    if (data.containsKey('ref_inventory_movement_id')) {
      context.handle(
        _refInventoryMovementIdMeta,
        refInventoryMovementId.isAcceptableOrUnknown(
          data['ref_inventory_movement_id']!,
          _refInventoryMovementIdMeta,
        ),
      );
    }
    if (data.containsKey('receipt_key')) {
      context.handle(
        _receiptKeyMeta,
        receiptKey.isAcceptableOrUnknown(data['receipt_key']!, _receiptKeyMeta),
      );
    }
    if (data.containsKey('posted_at')) {
      context.handle(
        _postedAtMeta,
        postedAt.isAcceptableOrUnknown(data['posted_at']!, _postedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_postedAtMeta);
    }
    if (data.containsKey('reversal_of_id')) {
      context.handle(
        _reversalOfIdMeta,
        reversalOfId.isAcceptableOrUnknown(
          data['reversal_of_id']!,
          _reversalOfIdMeta,
        ),
      );
    }
    if (data.containsKey('transfer_pair_id')) {
      context.handle(
        _transferPairIdMeta,
        transferPairId.isAcceptableOrUnknown(
          data['transfer_pair_id']!,
          _transferPairIdMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('edit_count')) {
      context.handle(
        _editCountMeta,
        editCount.isAcceptableOrUnknown(data['edit_count']!, _editCountMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountKobo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_kobo'],
      )!,
      partyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}party_id'],
      ),
      enterpriseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enterprise_id'],
      ),
      enterpriseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enterprise_name'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      ),
      refInventoryMovementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_inventory_movement_id'],
      ),
      receiptKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_key'],
      )!,
      postedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posted_at'],
      )!,
      reversalOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reversal_of_id'],
      ),
      transferPairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transfer_pair_id'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      editCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edit_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String id;
  final String tenantId;
  final String farmId;
  final String accountId;
  final String kind;
  final int amountKobo;
  final String? partyId;
  final String? enterpriseId;
  final String enterpriseName;
  final String? activityId;
  final String? refInventoryMovementId;
  final String receiptKey;
  final String postedAt;
  final String? reversalOfId;
  final String? transferPairId;
  final String description;

  /// How many times the farmer has corrected this entry. Edits are capped at 4
  /// so the audit trail stays meaningful (delete is always allowed).
  final int editCount;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Transaction({
    required this.id,
    required this.tenantId,
    required this.farmId,
    required this.accountId,
    required this.kind,
    required this.amountKobo,
    this.partyId,
    this.enterpriseId,
    required this.enterpriseName,
    this.activityId,
    this.refInventoryMovementId,
    required this.receiptKey,
    required this.postedAt,
    this.reversalOfId,
    this.transferPairId,
    required this.description,
    required this.editCount,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['farm_id'] = Variable<String>(farmId);
    map['account_id'] = Variable<String>(accountId);
    map['kind'] = Variable<String>(kind);
    map['amount_kobo'] = Variable<int>(amountKobo);
    if (!nullToAbsent || partyId != null) {
      map['party_id'] = Variable<String>(partyId);
    }
    if (!nullToAbsent || enterpriseId != null) {
      map['enterprise_id'] = Variable<String>(enterpriseId);
    }
    map['enterprise_name'] = Variable<String>(enterpriseName);
    if (!nullToAbsent || activityId != null) {
      map['activity_id'] = Variable<String>(activityId);
    }
    if (!nullToAbsent || refInventoryMovementId != null) {
      map['ref_inventory_movement_id'] = Variable<String>(
        refInventoryMovementId,
      );
    }
    map['receipt_key'] = Variable<String>(receiptKey);
    map['posted_at'] = Variable<String>(postedAt);
    if (!nullToAbsent || reversalOfId != null) {
      map['reversal_of_id'] = Variable<String>(reversalOfId);
    }
    if (!nullToAbsent || transferPairId != null) {
      map['transfer_pair_id'] = Variable<String>(transferPairId);
    }
    map['description'] = Variable<String>(description);
    map['edit_count'] = Variable<int>(editCount);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      farmId: Value(farmId),
      accountId: Value(accountId),
      kind: Value(kind),
      amountKobo: Value(amountKobo),
      partyId: partyId == null && nullToAbsent
          ? const Value.absent()
          : Value(partyId),
      enterpriseId: enterpriseId == null && nullToAbsent
          ? const Value.absent()
          : Value(enterpriseId),
      enterpriseName: Value(enterpriseName),
      activityId: activityId == null && nullToAbsent
          ? const Value.absent()
          : Value(activityId),
      refInventoryMovementId: refInventoryMovementId == null && nullToAbsent
          ? const Value.absent()
          : Value(refInventoryMovementId),
      receiptKey: Value(receiptKey),
      postedAt: Value(postedAt),
      reversalOfId: reversalOfId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversalOfId),
      transferPairId: transferPairId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferPairId),
      description: Value(description),
      editCount: Value(editCount),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      farmId: serializer.fromJson<String>(json['farmId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      kind: serializer.fromJson<String>(json['kind']),
      amountKobo: serializer.fromJson<int>(json['amountKobo']),
      partyId: serializer.fromJson<String?>(json['partyId']),
      enterpriseId: serializer.fromJson<String?>(json['enterpriseId']),
      enterpriseName: serializer.fromJson<String>(json['enterpriseName']),
      activityId: serializer.fromJson<String?>(json['activityId']),
      refInventoryMovementId: serializer.fromJson<String?>(
        json['refInventoryMovementId'],
      ),
      receiptKey: serializer.fromJson<String>(json['receiptKey']),
      postedAt: serializer.fromJson<String>(json['postedAt']),
      reversalOfId: serializer.fromJson<String?>(json['reversalOfId']),
      transferPairId: serializer.fromJson<String?>(json['transferPairId']),
      description: serializer.fromJson<String>(json['description']),
      editCount: serializer.fromJson<int>(json['editCount']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'farmId': serializer.toJson<String>(farmId),
      'accountId': serializer.toJson<String>(accountId),
      'kind': serializer.toJson<String>(kind),
      'amountKobo': serializer.toJson<int>(amountKobo),
      'partyId': serializer.toJson<String?>(partyId),
      'enterpriseId': serializer.toJson<String?>(enterpriseId),
      'enterpriseName': serializer.toJson<String>(enterpriseName),
      'activityId': serializer.toJson<String?>(activityId),
      'refInventoryMovementId': serializer.toJson<String?>(
        refInventoryMovementId,
      ),
      'receiptKey': serializer.toJson<String>(receiptKey),
      'postedAt': serializer.toJson<String>(postedAt),
      'reversalOfId': serializer.toJson<String?>(reversalOfId),
      'transferPairId': serializer.toJson<String?>(transferPairId),
      'description': serializer.toJson<String>(description),
      'editCount': serializer.toJson<int>(editCount),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Transaction copyWith({
    String? id,
    String? tenantId,
    String? farmId,
    String? accountId,
    String? kind,
    int? amountKobo,
    Value<String?> partyId = const Value.absent(),
    Value<String?> enterpriseId = const Value.absent(),
    String? enterpriseName,
    Value<String?> activityId = const Value.absent(),
    Value<String?> refInventoryMovementId = const Value.absent(),
    String? receiptKey,
    String? postedAt,
    Value<String?> reversalOfId = const Value.absent(),
    Value<String?> transferPairId = const Value.absent(),
    String? description,
    int? editCount,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Transaction(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    farmId: farmId ?? this.farmId,
    accountId: accountId ?? this.accountId,
    kind: kind ?? this.kind,
    amountKobo: amountKobo ?? this.amountKobo,
    partyId: partyId.present ? partyId.value : this.partyId,
    enterpriseId: enterpriseId.present ? enterpriseId.value : this.enterpriseId,
    enterpriseName: enterpriseName ?? this.enterpriseName,
    activityId: activityId.present ? activityId.value : this.activityId,
    refInventoryMovementId: refInventoryMovementId.present
        ? refInventoryMovementId.value
        : this.refInventoryMovementId,
    receiptKey: receiptKey ?? this.receiptKey,
    postedAt: postedAt ?? this.postedAt,
    reversalOfId: reversalOfId.present ? reversalOfId.value : this.reversalOfId,
    transferPairId: transferPairId.present
        ? transferPairId.value
        : this.transferPairId,
    description: description ?? this.description,
    editCount: editCount ?? this.editCount,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountKobo: data.amountKobo.present
          ? data.amountKobo.value
          : this.amountKobo,
      partyId: data.partyId.present ? data.partyId.value : this.partyId,
      enterpriseId: data.enterpriseId.present
          ? data.enterpriseId.value
          : this.enterpriseId,
      enterpriseName: data.enterpriseName.present
          ? data.enterpriseName.value
          : this.enterpriseName,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      refInventoryMovementId: data.refInventoryMovementId.present
          ? data.refInventoryMovementId.value
          : this.refInventoryMovementId,
      receiptKey: data.receiptKey.present
          ? data.receiptKey.value
          : this.receiptKey,
      postedAt: data.postedAt.present ? data.postedAt.value : this.postedAt,
      reversalOfId: data.reversalOfId.present
          ? data.reversalOfId.value
          : this.reversalOfId,
      transferPairId: data.transferPairId.present
          ? data.transferPairId.value
          : this.transferPairId,
      description: data.description.present
          ? data.description.value
          : this.description,
      editCount: data.editCount.present ? data.editCount.value : this.editCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('accountId: $accountId, ')
          ..write('kind: $kind, ')
          ..write('amountKobo: $amountKobo, ')
          ..write('partyId: $partyId, ')
          ..write('enterpriseId: $enterpriseId, ')
          ..write('enterpriseName: $enterpriseName, ')
          ..write('activityId: $activityId, ')
          ..write('refInventoryMovementId: $refInventoryMovementId, ')
          ..write('receiptKey: $receiptKey, ')
          ..write('postedAt: $postedAt, ')
          ..write('reversalOfId: $reversalOfId, ')
          ..write('transferPairId: $transferPairId, ')
          ..write('description: $description, ')
          ..write('editCount: $editCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    farmId,
    accountId,
    kind,
    amountKobo,
    partyId,
    enterpriseId,
    enterpriseName,
    activityId,
    refInventoryMovementId,
    receiptKey,
    postedAt,
    reversalOfId,
    transferPairId,
    description,
    editCount,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.farmId == this.farmId &&
          other.accountId == this.accountId &&
          other.kind == this.kind &&
          other.amountKobo == this.amountKobo &&
          other.partyId == this.partyId &&
          other.enterpriseId == this.enterpriseId &&
          other.enterpriseName == this.enterpriseName &&
          other.activityId == this.activityId &&
          other.refInventoryMovementId == this.refInventoryMovementId &&
          other.receiptKey == this.receiptKey &&
          other.postedAt == this.postedAt &&
          other.reversalOfId == this.reversalOfId &&
          other.transferPairId == this.transferPairId &&
          other.description == this.description &&
          other.editCount == this.editCount &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> farmId;
  final Value<String> accountId;
  final Value<String> kind;
  final Value<int> amountKobo;
  final Value<String?> partyId;
  final Value<String?> enterpriseId;
  final Value<String> enterpriseName;
  final Value<String?> activityId;
  final Value<String?> refInventoryMovementId;
  final Value<String> receiptKey;
  final Value<String> postedAt;
  final Value<String?> reversalOfId;
  final Value<String?> transferPairId;
  final Value<String> description;
  final Value<int> editCount;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.farmId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountKobo = const Value.absent(),
    this.partyId = const Value.absent(),
    this.enterpriseId = const Value.absent(),
    this.enterpriseName = const Value.absent(),
    this.activityId = const Value.absent(),
    this.refInventoryMovementId = const Value.absent(),
    this.receiptKey = const Value.absent(),
    this.postedAt = const Value.absent(),
    this.reversalOfId = const Value.absent(),
    this.transferPairId = const Value.absent(),
    this.description = const Value.absent(),
    this.editCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String tenantId,
    required String farmId,
    required String accountId,
    required String kind,
    required int amountKobo,
    this.partyId = const Value.absent(),
    this.enterpriseId = const Value.absent(),
    this.enterpriseName = const Value.absent(),
    this.activityId = const Value.absent(),
    this.refInventoryMovementId = const Value.absent(),
    this.receiptKey = const Value.absent(),
    required String postedAt,
    this.reversalOfId = const Value.absent(),
    this.transferPairId = const Value.absent(),
    this.description = const Value.absent(),
    this.editCount = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       farmId = Value(farmId),
       accountId = Value(accountId),
       kind = Value(kind),
       amountKobo = Value(amountKobo),
       postedAt = Value(postedAt),
       updatedAt = Value(updatedAt);
  static Insertable<Transaction> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? farmId,
    Expression<String>? accountId,
    Expression<String>? kind,
    Expression<int>? amountKobo,
    Expression<String>? partyId,
    Expression<String>? enterpriseId,
    Expression<String>? enterpriseName,
    Expression<String>? activityId,
    Expression<String>? refInventoryMovementId,
    Expression<String>? receiptKey,
    Expression<String>? postedAt,
    Expression<String>? reversalOfId,
    Expression<String>? transferPairId,
    Expression<String>? description,
    Expression<int>? editCount,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (farmId != null) 'farm_id': farmId,
      if (accountId != null) 'account_id': accountId,
      if (kind != null) 'kind': kind,
      if (amountKobo != null) 'amount_kobo': amountKobo,
      if (partyId != null) 'party_id': partyId,
      if (enterpriseId != null) 'enterprise_id': enterpriseId,
      if (enterpriseName != null) 'enterprise_name': enterpriseName,
      if (activityId != null) 'activity_id': activityId,
      if (refInventoryMovementId != null)
        'ref_inventory_movement_id': refInventoryMovementId,
      if (receiptKey != null) 'receipt_key': receiptKey,
      if (postedAt != null) 'posted_at': postedAt,
      if (reversalOfId != null) 'reversal_of_id': reversalOfId,
      if (transferPairId != null) 'transfer_pair_id': transferPairId,
      if (description != null) 'description': description,
      if (editCount != null) 'edit_count': editCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? farmId,
    Value<String>? accountId,
    Value<String>? kind,
    Value<int>? amountKobo,
    Value<String?>? partyId,
    Value<String?>? enterpriseId,
    Value<String>? enterpriseName,
    Value<String?>? activityId,
    Value<String?>? refInventoryMovementId,
    Value<String>? receiptKey,
    Value<String>? postedAt,
    Value<String?>? reversalOfId,
    Value<String?>? transferPairId,
    Value<String>? description,
    Value<int>? editCount,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      farmId: farmId ?? this.farmId,
      accountId: accountId ?? this.accountId,
      kind: kind ?? this.kind,
      amountKobo: amountKobo ?? this.amountKobo,
      partyId: partyId ?? this.partyId,
      enterpriseId: enterpriseId ?? this.enterpriseId,
      enterpriseName: enterpriseName ?? this.enterpriseName,
      activityId: activityId ?? this.activityId,
      refInventoryMovementId:
          refInventoryMovementId ?? this.refInventoryMovementId,
      receiptKey: receiptKey ?? this.receiptKey,
      postedAt: postedAt ?? this.postedAt,
      reversalOfId: reversalOfId ?? this.reversalOfId,
      transferPairId: transferPairId ?? this.transferPairId,
      description: description ?? this.description,
      editCount: editCount ?? this.editCount,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountKobo.present) {
      map['amount_kobo'] = Variable<int>(amountKobo.value);
    }
    if (partyId.present) {
      map['party_id'] = Variable<String>(partyId.value);
    }
    if (enterpriseId.present) {
      map['enterprise_id'] = Variable<String>(enterpriseId.value);
    }
    if (enterpriseName.present) {
      map['enterprise_name'] = Variable<String>(enterpriseName.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (refInventoryMovementId.present) {
      map['ref_inventory_movement_id'] = Variable<String>(
        refInventoryMovementId.value,
      );
    }
    if (receiptKey.present) {
      map['receipt_key'] = Variable<String>(receiptKey.value);
    }
    if (postedAt.present) {
      map['posted_at'] = Variable<String>(postedAt.value);
    }
    if (reversalOfId.present) {
      map['reversal_of_id'] = Variable<String>(reversalOfId.value);
    }
    if (transferPairId.present) {
      map['transfer_pair_id'] = Variable<String>(transferPairId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (editCount.present) {
      map['edit_count'] = Variable<int>(editCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('accountId: $accountId, ')
          ..write('kind: $kind, ')
          ..write('amountKobo: $amountKobo, ')
          ..write('partyId: $partyId, ')
          ..write('enterpriseId: $enterpriseId, ')
          ..write('enterpriseName: $enterpriseName, ')
          ..write('activityId: $activityId, ')
          ..write('refInventoryMovementId: $refInventoryMovementId, ')
          ..write('receiptKey: $receiptKey, ')
          ..write('postedAt: $postedAt, ')
          ..write('reversalOfId: $reversalOfId, ')
          ..write('transferPairId: $transferPairId, ')
          ..write('description: $description, ')
          ..write('editCount: $editCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncCursorsTable extends SyncCursors
    with TableInfo<$SyncCursorsTable, SyncCursor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCursorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastServerSeqAckedMeta =
      const VerificationMeta('lastServerSeqAcked');
  @override
  late final GeneratedColumn<int> lastServerSeqAcked = GeneratedColumn<int>(
    'last_server_seq_acked',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPullAtMeta = const VerificationMeta(
    'lastPullAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPullAt = GeneratedColumn<DateTime>(
    'last_pull_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tenantId,
    lastServerSeqAcked,
    lastPullAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_cursors';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCursor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('last_server_seq_acked')) {
      context.handle(
        _lastServerSeqAckedMeta,
        lastServerSeqAcked.isAcceptableOrUnknown(
          data['last_server_seq_acked']!,
          _lastServerSeqAckedMeta,
        ),
      );
    }
    if (data.containsKey('last_pull_at')) {
      context.handle(
        _lastPullAtMeta,
        lastPullAt.isAcceptableOrUnknown(
          data['last_pull_at']!,
          _lastPullAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tenantId};
  @override
  SyncCursor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCursor(
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      lastServerSeqAcked: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_server_seq_acked'],
      )!,
      lastPullAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_pull_at'],
      ),
    );
  }

  @override
  $SyncCursorsTable createAlias(String alias) {
    return $SyncCursorsTable(attachedDatabase, alias);
  }
}

class SyncCursor extends DataClass implements Insertable<SyncCursor> {
  final String tenantId;
  final int lastServerSeqAcked;
  final DateTime? lastPullAt;
  const SyncCursor({
    required this.tenantId,
    required this.lastServerSeqAcked,
    this.lastPullAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tenant_id'] = Variable<String>(tenantId);
    map['last_server_seq_acked'] = Variable<int>(lastServerSeqAcked);
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt);
    }
    return map;
  }

  SyncCursorsCompanion toCompanion(bool nullToAbsent) {
    return SyncCursorsCompanion(
      tenantId: Value(tenantId),
      lastServerSeqAcked: Value(lastServerSeqAcked),
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
    );
  }

  factory SyncCursor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCursor(
      tenantId: serializer.fromJson<String>(json['tenantId']),
      lastServerSeqAcked: serializer.fromJson<int>(json['lastServerSeqAcked']),
      lastPullAt: serializer.fromJson<DateTime?>(json['lastPullAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tenantId': serializer.toJson<String>(tenantId),
      'lastServerSeqAcked': serializer.toJson<int>(lastServerSeqAcked),
      'lastPullAt': serializer.toJson<DateTime?>(lastPullAt),
    };
  }

  SyncCursor copyWith({
    String? tenantId,
    int? lastServerSeqAcked,
    Value<DateTime?> lastPullAt = const Value.absent(),
  }) => SyncCursor(
    tenantId: tenantId ?? this.tenantId,
    lastServerSeqAcked: lastServerSeqAcked ?? this.lastServerSeqAcked,
    lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
  );
  SyncCursor copyWithCompanion(SyncCursorsCompanion data) {
    return SyncCursor(
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      lastServerSeqAcked: data.lastServerSeqAcked.present
          ? data.lastServerSeqAcked.value
          : this.lastServerSeqAcked,
      lastPullAt: data.lastPullAt.present
          ? data.lastPullAt.value
          : this.lastPullAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursor(')
          ..write('tenantId: $tenantId, ')
          ..write('lastServerSeqAcked: $lastServerSeqAcked, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tenantId, lastServerSeqAcked, lastPullAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCursor &&
          other.tenantId == this.tenantId &&
          other.lastServerSeqAcked == this.lastServerSeqAcked &&
          other.lastPullAt == this.lastPullAt);
}

class SyncCursorsCompanion extends UpdateCompanion<SyncCursor> {
  final Value<String> tenantId;
  final Value<int> lastServerSeqAcked;
  final Value<DateTime?> lastPullAt;
  final Value<int> rowid;
  const SyncCursorsCompanion({
    this.tenantId = const Value.absent(),
    this.lastServerSeqAcked = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCursorsCompanion.insert({
    required String tenantId,
    this.lastServerSeqAcked = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tenantId = Value(tenantId);
  static Insertable<SyncCursor> custom({
    Expression<String>? tenantId,
    Expression<int>? lastServerSeqAcked,
    Expression<DateTime>? lastPullAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tenantId != null) 'tenant_id': tenantId,
      if (lastServerSeqAcked != null)
        'last_server_seq_acked': lastServerSeqAcked,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCursorsCompanion copyWith({
    Value<String>? tenantId,
    Value<int>? lastServerSeqAcked,
    Value<DateTime?>? lastPullAt,
    Value<int>? rowid,
  }) {
    return SyncCursorsCompanion(
      tenantId: tenantId ?? this.tenantId,
      lastServerSeqAcked: lastServerSeqAcked ?? this.lastServerSeqAcked,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (lastServerSeqAcked.present) {
      map['last_server_seq_acked'] = Variable<int>(lastServerSeqAcked.value);
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCursorsCompanion(')
          ..write('tenantId: $tenantId, ')
          ..write('lastServerSeqAcked: $lastServerSeqAcked, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FarmBlocksTable extends FarmBlocks
    with TableInfo<$FarmBlocksTable, FarmBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FarmBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farmIdMeta = const VerificationMeta('farmId');
  @override
  late final GeneratedColumn<String> farmId = GeneratedColumn<String>(
    'farm_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaHaMeta = const VerificationMeta('areaHa');
  @override
  late final GeneratedColumn<double> areaHa = GeneratedColumn<double>(
    'area_ha',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cropTypeMeta = const VerificationMeta(
    'cropType',
  );
  @override
  late final GeneratedColumn<String> cropType = GeneratedColumn<String>(
    'crop_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('good'),
  );
  static const VerificationMeta _geometryGeojsonMeta = const VerificationMeta(
    'geometryGeojson',
  );
  @override
  late final GeneratedColumn<String> geometryGeojson = GeneratedColumn<String>(
    'geometry_geojson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    farmId,
    name,
    areaHa,
    cropType,
    status,
    geometryGeojson,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farms_farmblock';
  @override
  VerificationContext validateIntegrity(
    Insertable<FarmBlock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('farm_id')) {
      context.handle(
        _farmIdMeta,
        farmId.isAcceptableOrUnknown(data['farm_id']!, _farmIdMeta),
      );
    } else if (isInserting) {
      context.missing(_farmIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('area_ha')) {
      context.handle(
        _areaHaMeta,
        areaHa.isAcceptableOrUnknown(data['area_ha']!, _areaHaMeta),
      );
    }
    if (data.containsKey('crop_type')) {
      context.handle(
        _cropTypeMeta,
        cropType.isAcceptableOrUnknown(data['crop_type']!, _cropTypeMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('geometry_geojson')) {
      context.handle(
        _geometryGeojsonMeta,
        geometryGeojson.isAcceptableOrUnknown(
          data['geometry_geojson']!,
          _geometryGeojsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FarmBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FarmBlock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      farmId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      areaHa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}area_ha'],
      )!,
      cropType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}crop_type'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      geometryGeojson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geometry_geojson'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $FarmBlocksTable createAlias(String alias) {
    return $FarmBlocksTable(attachedDatabase, alias);
  }
}

class FarmBlock extends DataClass implements Insertable<FarmBlock> {
  final String id;
  final String tenantId;
  final String farmId;
  final String name;
  final double areaHa;
  final String? cropType;
  final String status;
  final String? geometryGeojson;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const FarmBlock({
    required this.id,
    required this.tenantId,
    required this.farmId,
    required this.name,
    required this.areaHa,
    this.cropType,
    required this.status,
    this.geometryGeojson,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['farm_id'] = Variable<String>(farmId);
    map['name'] = Variable<String>(name);
    map['area_ha'] = Variable<double>(areaHa);
    if (!nullToAbsent || cropType != null) {
      map['crop_type'] = Variable<String>(cropType);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || geometryGeojson != null) {
      map['geometry_geojson'] = Variable<String>(geometryGeojson);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  FarmBlocksCompanion toCompanion(bool nullToAbsent) {
    return FarmBlocksCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      farmId: Value(farmId),
      name: Value(name),
      areaHa: Value(areaHa),
      cropType: cropType == null && nullToAbsent
          ? const Value.absent()
          : Value(cropType),
      status: Value(status),
      geometryGeojson: geometryGeojson == null && nullToAbsent
          ? const Value.absent()
          : Value(geometryGeojson),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory FarmBlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FarmBlock(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      farmId: serializer.fromJson<String>(json['farmId']),
      name: serializer.fromJson<String>(json['name']),
      areaHa: serializer.fromJson<double>(json['areaHa']),
      cropType: serializer.fromJson<String?>(json['cropType']),
      status: serializer.fromJson<String>(json['status']),
      geometryGeojson: serializer.fromJson<String?>(json['geometryGeojson']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'farmId': serializer.toJson<String>(farmId),
      'name': serializer.toJson<String>(name),
      'areaHa': serializer.toJson<double>(areaHa),
      'cropType': serializer.toJson<String?>(cropType),
      'status': serializer.toJson<String>(status),
      'geometryGeojson': serializer.toJson<String?>(geometryGeojson),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  FarmBlock copyWith({
    String? id,
    String? tenantId,
    String? farmId,
    String? name,
    double? areaHa,
    Value<String?> cropType = const Value.absent(),
    String? status,
    Value<String?> geometryGeojson = const Value.absent(),
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => FarmBlock(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    farmId: farmId ?? this.farmId,
    name: name ?? this.name,
    areaHa: areaHa ?? this.areaHa,
    cropType: cropType.present ? cropType.value : this.cropType,
    status: status ?? this.status,
    geometryGeojson: geometryGeojson.present
        ? geometryGeojson.value
        : this.geometryGeojson,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  FarmBlock copyWithCompanion(FarmBlocksCompanion data) {
    return FarmBlock(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      farmId: data.farmId.present ? data.farmId.value : this.farmId,
      name: data.name.present ? data.name.value : this.name,
      areaHa: data.areaHa.present ? data.areaHa.value : this.areaHa,
      cropType: data.cropType.present ? data.cropType.value : this.cropType,
      status: data.status.present ? data.status.value : this.status,
      geometryGeojson: data.geometryGeojson.present
          ? data.geometryGeojson.value
          : this.geometryGeojson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FarmBlock(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('name: $name, ')
          ..write('areaHa: $areaHa, ')
          ..write('cropType: $cropType, ')
          ..write('status: $status, ')
          ..write('geometryGeojson: $geometryGeojson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    farmId,
    name,
    areaHa,
    cropType,
    status,
    geometryGeojson,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FarmBlock &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.farmId == this.farmId &&
          other.name == this.name &&
          other.areaHa == this.areaHa &&
          other.cropType == this.cropType &&
          other.status == this.status &&
          other.geometryGeojson == this.geometryGeojson &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class FarmBlocksCompanion extends UpdateCompanion<FarmBlock> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> farmId;
  final Value<String> name;
  final Value<double> areaHa;
  final Value<String?> cropType;
  final Value<String> status;
  final Value<String?> geometryGeojson;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const FarmBlocksCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.farmId = const Value.absent(),
    this.name = const Value.absent(),
    this.areaHa = const Value.absent(),
    this.cropType = const Value.absent(),
    this.status = const Value.absent(),
    this.geometryGeojson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FarmBlocksCompanion.insert({
    required String id,
    required String tenantId,
    required String farmId,
    required String name,
    this.areaHa = const Value.absent(),
    this.cropType = const Value.absent(),
    this.status = const Value.absent(),
    this.geometryGeojson = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       farmId = Value(farmId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<FarmBlock> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? farmId,
    Expression<String>? name,
    Expression<double>? areaHa,
    Expression<String>? cropType,
    Expression<String>? status,
    Expression<String>? geometryGeojson,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (farmId != null) 'farm_id': farmId,
      if (name != null) 'name': name,
      if (areaHa != null) 'area_ha': areaHa,
      if (cropType != null) 'crop_type': cropType,
      if (status != null) 'status': status,
      if (geometryGeojson != null) 'geometry_geojson': geometryGeojson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FarmBlocksCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? farmId,
    Value<String>? name,
    Value<double>? areaHa,
    Value<String?>? cropType,
    Value<String>? status,
    Value<String?>? geometryGeojson,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return FarmBlocksCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      farmId: farmId ?? this.farmId,
      name: name ?? this.name,
      areaHa: areaHa ?? this.areaHa,
      cropType: cropType ?? this.cropType,
      status: status ?? this.status,
      geometryGeojson: geometryGeojson ?? this.geometryGeojson,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (farmId.present) {
      map['farm_id'] = Variable<String>(farmId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (areaHa.present) {
      map['area_ha'] = Variable<double>(areaHa.value);
    }
    if (cropType.present) {
      map['crop_type'] = Variable<String>(cropType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (geometryGeojson.present) {
      map['geometry_geojson'] = Variable<String>(geometryGeojson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FarmBlocksCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('farmId: $farmId, ')
          ..write('name: $name, ')
          ..write('areaHa: $areaHa, ')
          ..write('cropType: $cropType, ')
          ..write('status: $status, ')
          ..write('geometryGeojson: $geometryGeojson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObstaclesTable extends Obstacles
    with TableInfo<$ObstaclesTable, Obstacle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObstaclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockIdMeta = const VerificationMeta(
    'blockId',
  );
  @override
  late final GeneratedColumn<String> blockId = GeneratedColumn<String>(
    'block_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _locationLatMeta = const VerificationMeta(
    'locationLat',
  );
  @override
  late final GeneratedColumn<double> locationLat = GeneratedColumn<double>(
    'location_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationLngMeta = const VerificationMeta(
    'locationLng',
  );
  @override
  late final GeneratedColumn<double> locationLng = GeneratedColumn<double>(
    'location_lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientSeqMeta = const VerificationMeta(
    'clientSeq',
  );
  @override
  late final GeneratedColumn<int> clientSeq = GeneratedColumn<int>(
    'client_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tenantId,
    blockId,
    name,
    type,
    locationLat,
    locationLng,
    updatedAt,
    deletedAt,
    clientSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'farms_obstacle';
  @override
  VerificationContext validateIntegrity(
    Insertable<Obstacle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('block_id')) {
      context.handle(
        _blockIdMeta,
        blockId.isAcceptableOrUnknown(data['block_id']!, _blockIdMeta),
      );
    } else if (isInserting) {
      context.missing(_blockIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('location_lat')) {
      context.handle(
        _locationLatMeta,
        locationLat.isAcceptableOrUnknown(
          data['location_lat']!,
          _locationLatMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_locationLatMeta);
    }
    if (data.containsKey('location_lng')) {
      context.handle(
        _locationLngMeta,
        locationLng.isAcceptableOrUnknown(
          data['location_lng']!,
          _locationLngMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_locationLngMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('client_seq')) {
      context.handle(
        _clientSeqMeta,
        clientSeq.isAcceptableOrUnknown(data['client_seq']!, _clientSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Obstacle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Obstacle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      blockId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      locationLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}location_lat'],
      )!,
      locationLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}location_lng'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      clientSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_seq'],
      )!,
    );
  }

  @override
  $ObstaclesTable createAlias(String alias) {
    return $ObstaclesTable(attachedDatabase, alias);
  }
}

class Obstacle extends DataClass implements Insertable<Obstacle> {
  final String id;
  final String tenantId;
  final String blockId;
  final String name;
  final String type;
  final double locationLat;
  final double locationLng;
  final String updatedAt;
  final String? deletedAt;
  final int clientSeq;
  const Obstacle({
    required this.id,
    required this.tenantId,
    required this.blockId,
    required this.name,
    required this.type,
    required this.locationLat,
    required this.locationLng,
    required this.updatedAt,
    this.deletedAt,
    required this.clientSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tenant_id'] = Variable<String>(tenantId);
    map['block_id'] = Variable<String>(blockId);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['location_lat'] = Variable<double>(locationLat);
    map['location_lng'] = Variable<double>(locationLng);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['client_seq'] = Variable<int>(clientSeq);
    return map;
  }

  ObstaclesCompanion toCompanion(bool nullToAbsent) {
    return ObstaclesCompanion(
      id: Value(id),
      tenantId: Value(tenantId),
      blockId: Value(blockId),
      name: Value(name),
      type: Value(type),
      locationLat: Value(locationLat),
      locationLng: Value(locationLng),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      clientSeq: Value(clientSeq),
    );
  }

  factory Obstacle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Obstacle(
      id: serializer.fromJson<String>(json['id']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      blockId: serializer.fromJson<String>(json['blockId']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      locationLat: serializer.fromJson<double>(json['locationLat']),
      locationLng: serializer.fromJson<double>(json['locationLng']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      clientSeq: serializer.fromJson<int>(json['clientSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tenantId': serializer.toJson<String>(tenantId),
      'blockId': serializer.toJson<String>(blockId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'locationLat': serializer.toJson<double>(locationLat),
      'locationLng': serializer.toJson<double>(locationLng),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'clientSeq': serializer.toJson<int>(clientSeq),
    };
  }

  Obstacle copyWith({
    String? id,
    String? tenantId,
    String? blockId,
    String? name,
    String? type,
    double? locationLat,
    double? locationLng,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    int? clientSeq,
  }) => Obstacle(
    id: id ?? this.id,
    tenantId: tenantId ?? this.tenantId,
    blockId: blockId ?? this.blockId,
    name: name ?? this.name,
    type: type ?? this.type,
    locationLat: locationLat ?? this.locationLat,
    locationLng: locationLng ?? this.locationLng,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    clientSeq: clientSeq ?? this.clientSeq,
  );
  Obstacle copyWithCompanion(ObstaclesCompanion data) {
    return Obstacle(
      id: data.id.present ? data.id.value : this.id,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      blockId: data.blockId.present ? data.blockId.value : this.blockId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      locationLat: data.locationLat.present
          ? data.locationLat.value
          : this.locationLat,
      locationLng: data.locationLng.present
          ? data.locationLng.value
          : this.locationLng,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      clientSeq: data.clientSeq.present ? data.clientSeq.value : this.clientSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Obstacle(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('blockId: $blockId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLng: $locationLng, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tenantId,
    blockId,
    name,
    type,
    locationLat,
    locationLng,
    updatedAt,
    deletedAt,
    clientSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Obstacle &&
          other.id == this.id &&
          other.tenantId == this.tenantId &&
          other.blockId == this.blockId &&
          other.name == this.name &&
          other.type == this.type &&
          other.locationLat == this.locationLat &&
          other.locationLng == this.locationLng &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.clientSeq == this.clientSeq);
}

class ObstaclesCompanion extends UpdateCompanion<Obstacle> {
  final Value<String> id;
  final Value<String> tenantId;
  final Value<String> blockId;
  final Value<String> name;
  final Value<String> type;
  final Value<double> locationLat;
  final Value<double> locationLng;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> clientSeq;
  final Value<int> rowid;
  const ObstaclesCompanion({
    this.id = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.blockId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.locationLat = const Value.absent(),
    this.locationLng = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObstaclesCompanion.insert({
    required String id,
    required String tenantId,
    required String blockId,
    required String name,
    this.type = const Value.absent(),
    required double locationLat,
    required double locationLng,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.clientSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tenantId = Value(tenantId),
       blockId = Value(blockId),
       name = Value(name),
       locationLat = Value(locationLat),
       locationLng = Value(locationLng),
       updatedAt = Value(updatedAt);
  static Insertable<Obstacle> custom({
    Expression<String>? id,
    Expression<String>? tenantId,
    Expression<String>? blockId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<double>? locationLat,
    Expression<double>? locationLng,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? clientSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tenantId != null) 'tenant_id': tenantId,
      if (blockId != null) 'block_id': blockId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (locationLat != null) 'location_lat': locationLat,
      if (locationLng != null) 'location_lng': locationLng,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (clientSeq != null) 'client_seq': clientSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObstaclesCompanion copyWith({
    Value<String>? id,
    Value<String>? tenantId,
    Value<String>? blockId,
    Value<String>? name,
    Value<String>? type,
    Value<double>? locationLat,
    Value<double>? locationLng,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? clientSeq,
    Value<int>? rowid,
  }) {
    return ObstaclesCompanion(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      blockId: blockId ?? this.blockId,
      name: name ?? this.name,
      type: type ?? this.type,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      clientSeq: clientSeq ?? this.clientSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (blockId.present) {
      map['block_id'] = Variable<String>(blockId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (locationLat.present) {
      map['location_lat'] = Variable<double>(locationLat.value);
    }
    if (locationLng.present) {
      map['location_lng'] = Variable<double>(locationLng.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (clientSeq.present) {
      map['client_seq'] = Variable<int>(clientSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObstaclesCompanion(')
          ..write('id: $id, ')
          ..write('tenantId: $tenantId, ')
          ..write('blockId: $blockId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLng: $locationLng, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('clientSeq: $clientSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final $SyncNotesTable syncNotes = $SyncNotesTable(this);
  late final $SyncTagsTable syncTags = $SyncTagsTable(this);
  late final $FarmsTable farms = $FarmsTable(this);
  late final $StaffMembershipsTable staffMemberships = $StaffMembershipsTable(
    this,
  );
  late final $PartiesTable parties = $PartiesTable(this);
  late final $EnterprisesTable enterprises = $EnterprisesTable(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $StoresTable stores = $StoresTable(this);
  late final $InventoryItemsTable inventoryItems = $InventoryItemsTable(this);
  late final $InventoryMovementsTable inventoryMovements =
      $InventoryMovementsTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $SyncCursorsTable syncCursors = $SyncCursorsTable(this);
  late final $FarmBlocksTable farmBlocks = $FarmBlocksTable(this);
  late final $ObstaclesTable obstacles = $ObstaclesTable(this);
  late final OutboxDao outboxDao = OutboxDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    outboxEntries,
    syncNotes,
    syncTags,
    farms,
    staffMemberships,
    parties,
    enterprises,
    activities,
    stores,
    inventoryItems,
    inventoryMovements,
    accounts,
    transactions,
    syncCursors,
    farmBlocks,
    obstacles,
  ];
}

typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      required String targetTable,
      required String rowId,
      required String op,
      required String payloadJson,
      required int clientSeq,
      Value<String?> baseUpdatedAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime> queuedAt,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      Value<String> targetTable,
      Value<String> rowId,
      Value<String> op,
      Value<String> payloadJson,
      Value<int> clientSeq,
      Value<String?> baseUpdatedAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime> queuedAt,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUpdatedAt => $composableBuilder(
    column: $table.baseUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUpdatedAt => $composableBuilder(
    column: $table.baseUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetTable => $composableBuilder(
    column: $table.targetTable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);

  GeneratedColumn<String> get baseUpdatedAt => $composableBuilder(
    column: $table.baseUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEntriesTable,
          OutboxEntry,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(_$AppDatabase db, $OutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> targetTable = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<String?> baseUpdatedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
              }) => OutboxEntriesCompanion(
                id: id,
                targetTable: targetTable,
                rowId: rowId,
                op: op,
                payloadJson: payloadJson,
                clientSeq: clientSeq,
                baseUpdatedAt: baseUpdatedAt,
                attempts: attempts,
                lastError: lastError,
                queuedAt: queuedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String targetTable,
                required String rowId,
                required String op,
                required String payloadJson,
                required int clientSeq,
                Value<String?> baseUpdatedAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
              }) => OutboxEntriesCompanion.insert(
                id: id,
                targetTable: targetTable,
                rowId: rowId,
                op: op,
                payloadJson: payloadJson,
                clientSeq: clientSeq,
                baseUpdatedAt: baseUpdatedAt,
                attempts: attempts,
                lastError: lastError,
                queuedAt: queuedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEntriesTable,
      OutboxEntry,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxEntry,
        BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
      ),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$SyncNotesTableCreateCompanionBuilder =
    SyncNotesCompanion Function({
      required String id,
      required String tenantId,
      required String title,
      Value<String> body,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$SyncNotesTableUpdateCompanionBuilder =
    SyncNotesCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> title,
      Value<String> body,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$SyncNotesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncNotesTable> {
  $$SyncNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncNotesTable> {
  $$SyncNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncNotesTable> {
  $$SyncNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$SyncNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncNotesTable,
          SyncNote,
          $$SyncNotesTableFilterComposer,
          $$SyncNotesTableOrderingComposer,
          $$SyncNotesTableAnnotationComposer,
          $$SyncNotesTableCreateCompanionBuilder,
          $$SyncNotesTableUpdateCompanionBuilder,
          (SyncNote, BaseReferences<_$AppDatabase, $SyncNotesTable, SyncNote>),
          SyncNote,
          PrefetchHooks Function()
        > {
  $$SyncNotesTableTableManager(_$AppDatabase db, $SyncNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncNotesCompanion(
                id: id,
                tenantId: tenantId,
                title: title,
                body: body,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String title,
                Value<String> body = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncNotesCompanion.insert(
                id: id,
                tenantId: tenantId,
                title: title,
                body: body,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncNotesTable,
      SyncNote,
      $$SyncNotesTableFilterComposer,
      $$SyncNotesTableOrderingComposer,
      $$SyncNotesTableAnnotationComposer,
      $$SyncNotesTableCreateCompanionBuilder,
      $$SyncNotesTableUpdateCompanionBuilder,
      (SyncNote, BaseReferences<_$AppDatabase, $SyncNotesTable, SyncNote>),
      SyncNote,
      PrefetchHooks Function()
    >;
typedef $$SyncTagsTableCreateCompanionBuilder =
    SyncTagsCompanion Function({
      required String id,
      required String tenantId,
      required String name,
      Value<String> color,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$SyncTagsTableUpdateCompanionBuilder =
    SyncTagsCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> name,
      Value<String> color,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$SyncTagsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncTagsTable> {
  $$SyncTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncTagsTable> {
  $$SyncTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncTagsTable> {
  $$SyncTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$SyncTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncTagsTable,
          SyncTag,
          $$SyncTagsTableFilterComposer,
          $$SyncTagsTableOrderingComposer,
          $$SyncTagsTableAnnotationComposer,
          $$SyncTagsTableCreateCompanionBuilder,
          $$SyncTagsTableUpdateCompanionBuilder,
          (SyncTag, BaseReferences<_$AppDatabase, $SyncTagsTable, SyncTag>),
          SyncTag,
          PrefetchHooks Function()
        > {
  $$SyncTagsTableTableManager(_$AppDatabase db, $SyncTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTagsCompanion(
                id: id,
                tenantId: tenantId,
                name: name,
                color: color,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String name,
                Value<String> color = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTagsCompanion.insert(
                id: id,
                tenantId: tenantId,
                name: name,
                color: color,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncTagsTable,
      SyncTag,
      $$SyncTagsTableFilterComposer,
      $$SyncTagsTableOrderingComposer,
      $$SyncTagsTableAnnotationComposer,
      $$SyncTagsTableCreateCompanionBuilder,
      $$SyncTagsTableUpdateCompanionBuilder,
      (SyncTag, BaseReferences<_$AppDatabase, $SyncTagsTable, SyncTag>),
      SyncTag,
      PrefetchHooks Function()
    >;
typedef $$FarmsTableCreateCompanionBuilder =
    FarmsCompanion Function({
      required String id,
      required String name,
      required String ownerUserId,
      Value<double?> locationLat,
      Value<double?> locationLng,
      Value<String?> boundaryGeojson,
      Value<String> addressText,
      Value<String> region,
      Value<String> modulesEnabledJson,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$FarmsTableUpdateCompanionBuilder =
    FarmsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> ownerUserId,
      Value<double?> locationLat,
      Value<double?> locationLng,
      Value<String?> boundaryGeojson,
      Value<String> addressText,
      Value<String> region,
      Value<String> modulesEnabledJson,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$FarmsTableFilterComposer extends Composer<_$AppDatabase, $FarmsTable> {
  $$FarmsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locationLng => $composableBuilder(
    column: $table.locationLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get boundaryGeojson => $composableBuilder(
    column: $table.boundaryGeojson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modulesEnabledJson => $composableBuilder(
    column: $table.modulesEnabledJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FarmsTableOrderingComposer
    extends Composer<_$AppDatabase, $FarmsTable> {
  $$FarmsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locationLng => $composableBuilder(
    column: $table.locationLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get boundaryGeojson => $composableBuilder(
    column: $table.boundaryGeojson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modulesEnabledJson => $composableBuilder(
    column: $table.modulesEnabledJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FarmsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FarmsTable> {
  $$FarmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get locationLng => $composableBuilder(
    column: $table.locationLng,
    builder: (column) => column,
  );

  GeneratedColumn<String> get boundaryGeojson => $composableBuilder(
    column: $table.boundaryGeojson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get modulesEnabledJson => $composableBuilder(
    column: $table.modulesEnabledJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$FarmsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FarmsTable,
          Farm,
          $$FarmsTableFilterComposer,
          $$FarmsTableOrderingComposer,
          $$FarmsTableAnnotationComposer,
          $$FarmsTableCreateCompanionBuilder,
          $$FarmsTableUpdateCompanionBuilder,
          (Farm, BaseReferences<_$AppDatabase, $FarmsTable, Farm>),
          Farm,
          PrefetchHooks Function()
        > {
  $$FarmsTableTableManager(_$AppDatabase db, $FarmsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FarmsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FarmsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FarmsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<double?> locationLat = const Value.absent(),
                Value<double?> locationLng = const Value.absent(),
                Value<String?> boundaryGeojson = const Value.absent(),
                Value<String> addressText = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<String> modulesEnabledJson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmsCompanion(
                id: id,
                name: name,
                ownerUserId: ownerUserId,
                locationLat: locationLat,
                locationLng: locationLng,
                boundaryGeojson: boundaryGeojson,
                addressText: addressText,
                region: region,
                modulesEnabledJson: modulesEnabledJson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String ownerUserId,
                Value<double?> locationLat = const Value.absent(),
                Value<double?> locationLng = const Value.absent(),
                Value<String?> boundaryGeojson = const Value.absent(),
                Value<String> addressText = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<String> modulesEnabledJson = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmsCompanion.insert(
                id: id,
                name: name,
                ownerUserId: ownerUserId,
                locationLat: locationLat,
                locationLng: locationLng,
                boundaryGeojson: boundaryGeojson,
                addressText: addressText,
                region: region,
                modulesEnabledJson: modulesEnabledJson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FarmsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FarmsTable,
      Farm,
      $$FarmsTableFilterComposer,
      $$FarmsTableOrderingComposer,
      $$FarmsTableAnnotationComposer,
      $$FarmsTableCreateCompanionBuilder,
      $$FarmsTableUpdateCompanionBuilder,
      (Farm, BaseReferences<_$AppDatabase, $FarmsTable, Farm>),
      Farm,
      PrefetchHooks Function()
    >;
typedef $$StaffMembershipsTableCreateCompanionBuilder =
    StaffMembershipsCompanion Function({
      required String id,
      required String userId,
      required String farmId,
      required String role,
      Value<String> userPhone,
      Value<String> userName,
      required String invitedAt,
      Value<String?> acceptedAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$StaffMembershipsTableUpdateCompanionBuilder =
    StaffMembershipsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> farmId,
      Value<String> role,
      Value<String> userPhone,
      Value<String> userName,
      Value<String> invitedAt,
      Value<String?> acceptedAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$StaffMembershipsTableFilterComposer
    extends Composer<_$AppDatabase, $StaffMembershipsTable> {
  $$StaffMembershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userPhone => $composableBuilder(
    column: $table.userPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invitedAt => $composableBuilder(
    column: $table.invitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StaffMembershipsTableOrderingComposer
    extends Composer<_$AppDatabase, $StaffMembershipsTable> {
  $$StaffMembershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userPhone => $composableBuilder(
    column: $table.userPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invitedAt => $composableBuilder(
    column: $table.invitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StaffMembershipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StaffMembershipsTable> {
  $$StaffMembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get userPhone =>
      $composableBuilder(column: $table.userPhone, builder: (column) => column);

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);

  GeneratedColumn<String> get invitedAt =>
      $composableBuilder(column: $table.invitedAt, builder: (column) => column);

  GeneratedColumn<String> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$StaffMembershipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StaffMembershipsTable,
          StaffMembership,
          $$StaffMembershipsTableFilterComposer,
          $$StaffMembershipsTableOrderingComposer,
          $$StaffMembershipsTableAnnotationComposer,
          $$StaffMembershipsTableCreateCompanionBuilder,
          $$StaffMembershipsTableUpdateCompanionBuilder,
          (
            StaffMembership,
            BaseReferences<
              _$AppDatabase,
              $StaffMembershipsTable,
              StaffMembership
            >,
          ),
          StaffMembership,
          PrefetchHooks Function()
        > {
  $$StaffMembershipsTableTableManager(
    _$AppDatabase db,
    $StaffMembershipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StaffMembershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StaffMembershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StaffMembershipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> userPhone = const Value.absent(),
                Value<String> userName = const Value.absent(),
                Value<String> invitedAt = const Value.absent(),
                Value<String?> acceptedAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffMembershipsCompanion(
                id: id,
                userId: userId,
                farmId: farmId,
                role: role,
                userPhone: userPhone,
                userName: userName,
                invitedAt: invitedAt,
                acceptedAt: acceptedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String farmId,
                required String role,
                Value<String> userPhone = const Value.absent(),
                Value<String> userName = const Value.absent(),
                required String invitedAt,
                Value<String?> acceptedAt = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffMembershipsCompanion.insert(
                id: id,
                userId: userId,
                farmId: farmId,
                role: role,
                userPhone: userPhone,
                userName: userName,
                invitedAt: invitedAt,
                acceptedAt: acceptedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StaffMembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StaffMembershipsTable,
      StaffMembership,
      $$StaffMembershipsTableFilterComposer,
      $$StaffMembershipsTableOrderingComposer,
      $$StaffMembershipsTableAnnotationComposer,
      $$StaffMembershipsTableCreateCompanionBuilder,
      $$StaffMembershipsTableUpdateCompanionBuilder,
      (
        StaffMembership,
        BaseReferences<_$AppDatabase, $StaffMembershipsTable, StaffMembership>,
      ),
      StaffMembership,
      PrefetchHooks Function()
    >;
typedef $$PartiesTableCreateCompanionBuilder =
    PartiesCompanion Function({
      required String id,
      required String tenantId,
      required String name,
      required String kind,
      Value<String> contactJson,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$PartiesTableUpdateCompanionBuilder =
    PartiesCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> name,
      Value<String> kind,
      Value<String> contactJson,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$PartiesTableFilterComposer
    extends Composer<_$AppDatabase, $PartiesTable> {
  $$PartiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactJson => $composableBuilder(
    column: $table.contactJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartiesTableOrderingComposer
    extends Composer<_$AppDatabase, $PartiesTable> {
  $$PartiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactJson => $composableBuilder(
    column: $table.contactJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartiesTable> {
  $$PartiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get contactJson => $composableBuilder(
    column: $table.contactJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$PartiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PartiesTable,
          Party,
          $$PartiesTableFilterComposer,
          $$PartiesTableOrderingComposer,
          $$PartiesTableAnnotationComposer,
          $$PartiesTableCreateCompanionBuilder,
          $$PartiesTableUpdateCompanionBuilder,
          (Party, BaseReferences<_$AppDatabase, $PartiesTable, Party>),
          Party,
          PrefetchHooks Function()
        > {
  $$PartiesTableTableManager(_$AppDatabase db, $PartiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> contactJson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartiesCompanion(
                id: id,
                tenantId: tenantId,
                name: name,
                kind: kind,
                contactJson: contactJson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String name,
                required String kind,
                Value<String> contactJson = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartiesCompanion.insert(
                id: id,
                tenantId: tenantId,
                name: name,
                kind: kind,
                contactJson: contactJson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PartiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PartiesTable,
      Party,
      $$PartiesTableFilterComposer,
      $$PartiesTableOrderingComposer,
      $$PartiesTableAnnotationComposer,
      $$PartiesTableCreateCompanionBuilder,
      $$PartiesTableUpdateCompanionBuilder,
      (Party, BaseReferences<_$AppDatabase, $PartiesTable, Party>),
      Party,
      PrefetchHooks Function()
    >;
typedef $$EnterprisesTableCreateCompanionBuilder =
    EnterprisesCompanion Function({
      required String id,
      required String tenantId,
      required String farmId,
      required String type,
      required String name,
      Value<String> lifecycleState,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<String> attrsJson,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$EnterprisesTableUpdateCompanionBuilder =
    EnterprisesCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> farmId,
      Value<String> type,
      Value<String> name,
      Value<String> lifecycleState,
      Value<String?> startDate,
      Value<String?> endDate,
      Value<String> attrsJson,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$EnterprisesTableFilterComposer
    extends Composer<_$AppDatabase, $EnterprisesTable> {
  $$EnterprisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attrsJson => $composableBuilder(
    column: $table.attrsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EnterprisesTableOrderingComposer
    extends Composer<_$AppDatabase, $EnterprisesTable> {
  $$EnterprisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attrsJson => $composableBuilder(
    column: $table.attrsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EnterprisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EnterprisesTable> {
  $$EnterprisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get lifecycleState => $composableBuilder(
    column: $table.lifecycleState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get attrsJson =>
      $composableBuilder(column: $table.attrsJson, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$EnterprisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EnterprisesTable,
          Enterprise,
          $$EnterprisesTableFilterComposer,
          $$EnterprisesTableOrderingComposer,
          $$EnterprisesTableAnnotationComposer,
          $$EnterprisesTableCreateCompanionBuilder,
          $$EnterprisesTableUpdateCompanionBuilder,
          (
            Enterprise,
            BaseReferences<_$AppDatabase, $EnterprisesTable, Enterprise>,
          ),
          Enterprise,
          PrefetchHooks Function()
        > {
  $$EnterprisesTableTableManager(_$AppDatabase db, $EnterprisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnterprisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnterprisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnterprisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String> attrsJson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnterprisesCompanion(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                type: type,
                name: name,
                lifecycleState: lifecycleState,
                startDate: startDate,
                endDate: endDate,
                attrsJson: attrsJson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String farmId,
                required String type,
                required String name,
                Value<String> lifecycleState = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String> attrsJson = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnterprisesCompanion.insert(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                type: type,
                name: name,
                lifecycleState: lifecycleState,
                startDate: startDate,
                endDate: endDate,
                attrsJson: attrsJson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EnterprisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EnterprisesTable,
      Enterprise,
      $$EnterprisesTableFilterComposer,
      $$EnterprisesTableOrderingComposer,
      $$EnterprisesTableAnnotationComposer,
      $$EnterprisesTableCreateCompanionBuilder,
      $$EnterprisesTableUpdateCompanionBuilder,
      (
        Enterprise,
        BaseReferences<_$AppDatabase, $EnterprisesTable, Enterprise>,
      ),
      Enterprise,
      PrefetchHooks Function()
    >;
typedef $$ActivitiesTableCreateCompanionBuilder =
    ActivitiesCompanion Function({
      required String id,
      required String tenantId,
      required String enterpriseId,
      required String type,
      Value<String?> actorUserId,
      Value<String?> performedByUserId,
      Value<String> performedByLabel,
      required String occurredAt,
      Value<String> weather,
      Value<double?> gpsLat,
      Value<double?> gpsLng,
      Value<String> photoKeysJson,
      Value<int> costKobo,
      Value<String> notes,
      Value<String> attrsJson,
      Value<String?> approvedAt,
      Value<String?> approvedBy,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$ActivitiesTableUpdateCompanionBuilder =
    ActivitiesCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> enterpriseId,
      Value<String> type,
      Value<String?> actorUserId,
      Value<String?> performedByUserId,
      Value<String> performedByLabel,
      Value<String> occurredAt,
      Value<String> weather,
      Value<double?> gpsLat,
      Value<double?> gpsLng,
      Value<String> photoKeysJson,
      Value<int> costKobo,
      Value<String> notes,
      Value<String> attrsJson,
      Value<String?> approvedAt,
      Value<String?> approvedBy,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enterpriseId => $composableBuilder(
    column: $table.enterpriseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get performedByUserId => $composableBuilder(
    column: $table.performedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get performedByLabel => $composableBuilder(
    column: $table.performedByLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsLat => $composableBuilder(
    column: $table.gpsLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsLng => $composableBuilder(
    column: $table.gpsLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoKeysJson => $composableBuilder(
    column: $table.photoKeysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costKobo => $composableBuilder(
    column: $table.costKobo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attrsJson => $composableBuilder(
    column: $table.attrsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approvedBy => $composableBuilder(
    column: $table.approvedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enterpriseId => $composableBuilder(
    column: $table.enterpriseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get performedByUserId => $composableBuilder(
    column: $table.performedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get performedByLabel => $composableBuilder(
    column: $table.performedByLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsLat => $composableBuilder(
    column: $table.gpsLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsLng => $composableBuilder(
    column: $table.gpsLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoKeysJson => $composableBuilder(
    column: $table.photoKeysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costKobo => $composableBuilder(
    column: $table.costKobo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attrsJson => $composableBuilder(
    column: $table.attrsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approvedBy => $composableBuilder(
    column: $table.approvedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get enterpriseId => $composableBuilder(
    column: $table.enterpriseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get performedByUserId => $composableBuilder(
    column: $table.performedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get performedByLabel => $composableBuilder(
    column: $table.performedByLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weather =>
      $composableBuilder(column: $table.weather, builder: (column) => column);

  GeneratedColumn<double> get gpsLat =>
      $composableBuilder(column: $table.gpsLat, builder: (column) => column);

  GeneratedColumn<double> get gpsLng =>
      $composableBuilder(column: $table.gpsLng, builder: (column) => column);

  GeneratedColumn<String> get photoKeysJson => $composableBuilder(
    column: $table.photoKeysJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costKobo =>
      $composableBuilder(column: $table.costKobo, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get attrsJson =>
      $composableBuilder(column: $table.attrsJson, builder: (column) => column);

  GeneratedColumn<String> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get approvedBy => $composableBuilder(
    column: $table.approvedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          Activity,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (Activity, BaseReferences<_$AppDatabase, $ActivitiesTable, Activity>),
          Activity,
          PrefetchHooks Function()
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> enterpriseId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> actorUserId = const Value.absent(),
                Value<String?> performedByUserId = const Value.absent(),
                Value<String> performedByLabel = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String> weather = const Value.absent(),
                Value<double?> gpsLat = const Value.absent(),
                Value<double?> gpsLng = const Value.absent(),
                Value<String> photoKeysJson = const Value.absent(),
                Value<int> costKobo = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> attrsJson = const Value.absent(),
                Value<String?> approvedAt = const Value.absent(),
                Value<String?> approvedBy = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                tenantId: tenantId,
                enterpriseId: enterpriseId,
                type: type,
                actorUserId: actorUserId,
                performedByUserId: performedByUserId,
                performedByLabel: performedByLabel,
                occurredAt: occurredAt,
                weather: weather,
                gpsLat: gpsLat,
                gpsLng: gpsLng,
                photoKeysJson: photoKeysJson,
                costKobo: costKobo,
                notes: notes,
                attrsJson: attrsJson,
                approvedAt: approvedAt,
                approvedBy: approvedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String enterpriseId,
                required String type,
                Value<String?> actorUserId = const Value.absent(),
                Value<String?> performedByUserId = const Value.absent(),
                Value<String> performedByLabel = const Value.absent(),
                required String occurredAt,
                Value<String> weather = const Value.absent(),
                Value<double?> gpsLat = const Value.absent(),
                Value<double?> gpsLng = const Value.absent(),
                Value<String> photoKeysJson = const Value.absent(),
                Value<int> costKobo = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> attrsJson = const Value.absent(),
                Value<String?> approvedAt = const Value.absent(),
                Value<String?> approvedBy = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                tenantId: tenantId,
                enterpriseId: enterpriseId,
                type: type,
                actorUserId: actorUserId,
                performedByUserId: performedByUserId,
                performedByLabel: performedByLabel,
                occurredAt: occurredAt,
                weather: weather,
                gpsLat: gpsLat,
                gpsLng: gpsLng,
                photoKeysJson: photoKeysJson,
                costKobo: costKobo,
                notes: notes,
                attrsJson: attrsJson,
                approvedAt: approvedAt,
                approvedBy: approvedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      Activity,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (Activity, BaseReferences<_$AppDatabase, $ActivitiesTable, Activity>),
      Activity,
      PrefetchHooks Function()
    >;
typedef $$StoresTableCreateCompanionBuilder =
    StoresCompanion Function({
      required String id,
      required String tenantId,
      required String farmId,
      required String name,
      Value<String> locationNote,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$StoresTableUpdateCompanionBuilder =
    StoresCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> farmId,
      Value<String> name,
      Value<String> locationNote,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$StoresTableFilterComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationNote => $composableBuilder(
    column: $table.locationNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoresTableOrderingComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationNote => $composableBuilder(
    column: $table.locationNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get locationNote => $composableBuilder(
    column: $table.locationNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$StoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoresTable,
          Store,
          $$StoresTableFilterComposer,
          $$StoresTableOrderingComposer,
          $$StoresTableAnnotationComposer,
          $$StoresTableCreateCompanionBuilder,
          $$StoresTableUpdateCompanionBuilder,
          (Store, BaseReferences<_$AppDatabase, $StoresTable, Store>),
          Store,
          PrefetchHooks Function()
        > {
  $$StoresTableTableManager(_$AppDatabase db, $StoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> locationNote = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                name: name,
                locationNote: locationNote,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String farmId,
                required String name,
                Value<String> locationNote = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion.insert(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                name: name,
                locationNote: locationNote,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoresTable,
      Store,
      $$StoresTableFilterComposer,
      $$StoresTableOrderingComposer,
      $$StoresTableAnnotationComposer,
      $$StoresTableCreateCompanionBuilder,
      $$StoresTableUpdateCompanionBuilder,
      (Store, BaseReferences<_$AppDatabase, $StoresTable, Store>),
      Store,
      PrefetchHooks Function()
    >;
typedef $$InventoryItemsTableCreateCompanionBuilder =
    InventoryItemsCompanion Function({
      required String id,
      required String tenantId,
      required String farmId,
      required String name,
      Value<String> category,
      Value<String> unit,
      Value<String> valuationMethod,
      Value<double> reorderLevel,
      Value<String> sku,
      Value<double> onHand,
      Value<int> valueKobo,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$InventoryItemsTableUpdateCompanionBuilder =
    InventoryItemsCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> farmId,
      Value<String> name,
      Value<String> category,
      Value<String> unit,
      Value<String> valuationMethod,
      Value<double> reorderLevel,
      Value<String> sku,
      Value<double> onHand,
      Value<int> valueKobo,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$InventoryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valuationMethod => $composableBuilder(
    column: $table.valuationMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get reorderLevel => $composableBuilder(
    column: $table.reorderLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get onHand => $composableBuilder(
    column: $table.onHand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueKobo => $composableBuilder(
    column: $table.valueKobo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InventoryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valuationMethod => $composableBuilder(
    column: $table.valuationMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get reorderLevel => $composableBuilder(
    column: $table.reorderLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get onHand => $composableBuilder(
    column: $table.onHand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueKobo => $composableBuilder(
    column: $table.valueKobo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InventoryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get valuationMethod => $composableBuilder(
    column: $table.valuationMethod,
    builder: (column) => column,
  );

  GeneratedColumn<double> get reorderLevel => $composableBuilder(
    column: $table.reorderLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<double> get onHand =>
      $composableBuilder(column: $table.onHand, builder: (column) => column);

  GeneratedColumn<int> get valueKobo =>
      $composableBuilder(column: $table.valueKobo, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$InventoryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryItemsTable,
          InventoryItem,
          $$InventoryItemsTableFilterComposer,
          $$InventoryItemsTableOrderingComposer,
          $$InventoryItemsTableAnnotationComposer,
          $$InventoryItemsTableCreateCompanionBuilder,
          $$InventoryItemsTableUpdateCompanionBuilder,
          (
            InventoryItem,
            BaseReferences<_$AppDatabase, $InventoryItemsTable, InventoryItem>,
          ),
          InventoryItem,
          PrefetchHooks Function()
        > {
  $$InventoryItemsTableTableManager(
    _$AppDatabase db,
    $InventoryItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> valuationMethod = const Value.absent(),
                Value<double> reorderLevel = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<double> onHand = const Value.absent(),
                Value<int> valueKobo = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryItemsCompanion(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                name: name,
                category: category,
                unit: unit,
                valuationMethod: valuationMethod,
                reorderLevel: reorderLevel,
                sku: sku,
                onHand: onHand,
                valueKobo: valueKobo,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String farmId,
                required String name,
                Value<String> category = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> valuationMethod = const Value.absent(),
                Value<double> reorderLevel = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<double> onHand = const Value.absent(),
                Value<int> valueKobo = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryItemsCompanion.insert(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                name: name,
                category: category,
                unit: unit,
                valuationMethod: valuationMethod,
                reorderLevel: reorderLevel,
                sku: sku,
                onHand: onHand,
                valueKobo: valueKobo,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InventoryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryItemsTable,
      InventoryItem,
      $$InventoryItemsTableFilterComposer,
      $$InventoryItemsTableOrderingComposer,
      $$InventoryItemsTableAnnotationComposer,
      $$InventoryItemsTableCreateCompanionBuilder,
      $$InventoryItemsTableUpdateCompanionBuilder,
      (
        InventoryItem,
        BaseReferences<_$AppDatabase, $InventoryItemsTable, InventoryItem>,
      ),
      InventoryItem,
      PrefetchHooks Function()
    >;
typedef $$InventoryMovementsTableCreateCompanionBuilder =
    InventoryMovementsCompanion Function({
      required String id,
      required String tenantId,
      required String itemId,
      required String storeId,
      required String op,
      required double qty,
      Value<int> unitCostKobo,
      Value<String?> refActivityId,
      Value<String?> transferPairId,
      Value<String> notes,
      required String occurredAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$InventoryMovementsTableUpdateCompanionBuilder =
    InventoryMovementsCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> itemId,
      Value<String> storeId,
      Value<String> op,
      Value<double> qty,
      Value<int> unitCostKobo,
      Value<String?> refActivityId,
      Value<String?> transferPairId,
      Value<String> notes,
      Value<String> occurredAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$InventoryMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostKobo => $composableBuilder(
    column: $table.unitCostKobo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refActivityId => $composableBuilder(
    column: $table.refActivityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transferPairId => $composableBuilder(
    column: $table.transferPairId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InventoryMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostKobo => $composableBuilder(
    column: $table.unitCostKobo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refActivityId => $composableBuilder(
    column: $table.refActivityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transferPairId => $composableBuilder(
    column: $table.transferPairId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InventoryMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get unitCostKobo => $composableBuilder(
    column: $table.unitCostKobo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refActivityId => $composableBuilder(
    column: $table.refActivityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transferPairId => $composableBuilder(
    column: $table.transferPairId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$InventoryMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryMovementsTable,
          InventoryMovement,
          $$InventoryMovementsTableFilterComposer,
          $$InventoryMovementsTableOrderingComposer,
          $$InventoryMovementsTableAnnotationComposer,
          $$InventoryMovementsTableCreateCompanionBuilder,
          $$InventoryMovementsTableUpdateCompanionBuilder,
          (
            InventoryMovement,
            BaseReferences<
              _$AppDatabase,
              $InventoryMovementsTable,
              InventoryMovement
            >,
          ),
          InventoryMovement,
          PrefetchHooks Function()
        > {
  $$InventoryMovementsTableTableManager(
    _$AppDatabase db,
    $InventoryMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryMovementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<double> qty = const Value.absent(),
                Value<int> unitCostKobo = const Value.absent(),
                Value<String?> refActivityId = const Value.absent(),
                Value<String?> transferPairId = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryMovementsCompanion(
                id: id,
                tenantId: tenantId,
                itemId: itemId,
                storeId: storeId,
                op: op,
                qty: qty,
                unitCostKobo: unitCostKobo,
                refActivityId: refActivityId,
                transferPairId: transferPairId,
                notes: notes,
                occurredAt: occurredAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String itemId,
                required String storeId,
                required String op,
                required double qty,
                Value<int> unitCostKobo = const Value.absent(),
                Value<String?> refActivityId = const Value.absent(),
                Value<String?> transferPairId = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required String occurredAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryMovementsCompanion.insert(
                id: id,
                tenantId: tenantId,
                itemId: itemId,
                storeId: storeId,
                op: op,
                qty: qty,
                unitCostKobo: unitCostKobo,
                refActivityId: refActivityId,
                transferPairId: transferPairId,
                notes: notes,
                occurredAt: occurredAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InventoryMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryMovementsTable,
      InventoryMovement,
      $$InventoryMovementsTableFilterComposer,
      $$InventoryMovementsTableOrderingComposer,
      $$InventoryMovementsTableAnnotationComposer,
      $$InventoryMovementsTableCreateCompanionBuilder,
      $$InventoryMovementsTableUpdateCompanionBuilder,
      (
        InventoryMovement,
        BaseReferences<
          _$AppDatabase,
          $InventoryMovementsTable,
          InventoryMovement
        >,
      ),
      InventoryMovement,
      PrefetchHooks Function()
    >;
typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      required String id,
      required String tenantId,
      required String farmId,
      Value<String> type,
      required String name,
      Value<int> openingBalanceKobo,
      Value<String> currency,
      Value<int> balanceKobo,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> farmId,
      Value<String> type,
      Value<String> name,
      Value<int> openingBalanceKobo,
      Value<String> currency,
      Value<int> balanceKobo,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingBalanceKobo => $composableBuilder(
    column: $table.openingBalanceKobo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceKobo => $composableBuilder(
    column: $table.balanceKobo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingBalanceKobo => $composableBuilder(
    column: $table.openingBalanceKobo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceKobo => $composableBuilder(
    column: $table.balanceKobo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get openingBalanceKobo => $composableBuilder(
    column: $table.openingBalanceKobo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get balanceKobo => $composableBuilder(
    column: $table.balanceKobo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> openingBalanceKobo = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> balanceKobo = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                type: type,
                name: name,
                openingBalanceKobo: openingBalanceKobo,
                currency: currency,
                balanceKobo: balanceKobo,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String farmId,
                Value<String> type = const Value.absent(),
                required String name,
                Value<int> openingBalanceKobo = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> balanceKobo = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                type: type,
                name: name,
                openingBalanceKobo: openingBalanceKobo,
                currency: currency,
                balanceKobo: balanceKobo,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String tenantId,
      required String farmId,
      required String accountId,
      required String kind,
      required int amountKobo,
      Value<String?> partyId,
      Value<String?> enterpriseId,
      Value<String> enterpriseName,
      Value<String?> activityId,
      Value<String?> refInventoryMovementId,
      Value<String> receiptKey,
      required String postedAt,
      Value<String?> reversalOfId,
      Value<String?> transferPairId,
      Value<String> description,
      Value<int> editCount,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> farmId,
      Value<String> accountId,
      Value<String> kind,
      Value<int> amountKobo,
      Value<String?> partyId,
      Value<String?> enterpriseId,
      Value<String> enterpriseName,
      Value<String?> activityId,
      Value<String?> refInventoryMovementId,
      Value<String> receiptKey,
      Value<String> postedAt,
      Value<String?> reversalOfId,
      Value<String?> transferPairId,
      Value<String> description,
      Value<int> editCount,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountKobo => $composableBuilder(
    column: $table.amountKobo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partyId => $composableBuilder(
    column: $table.partyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enterpriseId => $composableBuilder(
    column: $table.enterpriseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enterpriseName => $composableBuilder(
    column: $table.enterpriseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refInventoryMovementId => $composableBuilder(
    column: $table.refInventoryMovementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptKey => $composableBuilder(
    column: $table.receiptKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postedAt => $composableBuilder(
    column: $table.postedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversalOfId => $composableBuilder(
    column: $table.reversalOfId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transferPairId => $composableBuilder(
    column: $table.transferPairId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get editCount => $composableBuilder(
    column: $table.editCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountKobo => $composableBuilder(
    column: $table.amountKobo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partyId => $composableBuilder(
    column: $table.partyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enterpriseId => $composableBuilder(
    column: $table.enterpriseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enterpriseName => $composableBuilder(
    column: $table.enterpriseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refInventoryMovementId => $composableBuilder(
    column: $table.refInventoryMovementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptKey => $composableBuilder(
    column: $table.receiptKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postedAt => $composableBuilder(
    column: $table.postedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversalOfId => $composableBuilder(
    column: $table.reversalOfId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transferPairId => $composableBuilder(
    column: $table.transferPairId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get editCount => $composableBuilder(
    column: $table.editCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountKobo => $composableBuilder(
    column: $table.amountKobo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partyId =>
      $composableBuilder(column: $table.partyId, builder: (column) => column);

  GeneratedColumn<String> get enterpriseId => $composableBuilder(
    column: $table.enterpriseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enterpriseName => $composableBuilder(
    column: $table.enterpriseName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refInventoryMovementId => $composableBuilder(
    column: $table.refInventoryMovementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptKey => $composableBuilder(
    column: $table.receiptKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get postedAt =>
      $composableBuilder(column: $table.postedAt, builder: (column) => column);

  GeneratedColumn<String> get reversalOfId => $composableBuilder(
    column: $table.reversalOfId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transferPairId => $composableBuilder(
    column: $table.transferPairId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get editCount =>
      $composableBuilder(column: $table.editCount, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            Transaction,
            BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
          ),
          Transaction,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountKobo = const Value.absent(),
                Value<String?> partyId = const Value.absent(),
                Value<String?> enterpriseId = const Value.absent(),
                Value<String> enterpriseName = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<String?> refInventoryMovementId = const Value.absent(),
                Value<String> receiptKey = const Value.absent(),
                Value<String> postedAt = const Value.absent(),
                Value<String?> reversalOfId = const Value.absent(),
                Value<String?> transferPairId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> editCount = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                accountId: accountId,
                kind: kind,
                amountKobo: amountKobo,
                partyId: partyId,
                enterpriseId: enterpriseId,
                enterpriseName: enterpriseName,
                activityId: activityId,
                refInventoryMovementId: refInventoryMovementId,
                receiptKey: receiptKey,
                postedAt: postedAt,
                reversalOfId: reversalOfId,
                transferPairId: transferPairId,
                description: description,
                editCount: editCount,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String farmId,
                required String accountId,
                required String kind,
                required int amountKobo,
                Value<String?> partyId = const Value.absent(),
                Value<String?> enterpriseId = const Value.absent(),
                Value<String> enterpriseName = const Value.absent(),
                Value<String?> activityId = const Value.absent(),
                Value<String?> refInventoryMovementId = const Value.absent(),
                Value<String> receiptKey = const Value.absent(),
                required String postedAt,
                Value<String?> reversalOfId = const Value.absent(),
                Value<String?> transferPairId = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> editCount = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                accountId: accountId,
                kind: kind,
                amountKobo: amountKobo,
                partyId: partyId,
                enterpriseId: enterpriseId,
                enterpriseName: enterpriseName,
                activityId: activityId,
                refInventoryMovementId: refInventoryMovementId,
                receiptKey: receiptKey,
                postedAt: postedAt,
                reversalOfId: reversalOfId,
                transferPairId: transferPairId,
                description: description,
                editCount: editCount,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        Transaction,
        BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
      ),
      Transaction,
      PrefetchHooks Function()
    >;
typedef $$SyncCursorsTableCreateCompanionBuilder =
    SyncCursorsCompanion Function({
      required String tenantId,
      Value<int> lastServerSeqAcked,
      Value<DateTime?> lastPullAt,
      Value<int> rowid,
    });
typedef $$SyncCursorsTableUpdateCompanionBuilder =
    SyncCursorsCompanion Function({
      Value<String> tenantId,
      Value<int> lastServerSeqAcked,
      Value<DateTime?> lastPullAt,
      Value<int> rowid,
    });

class $$SyncCursorsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastServerSeqAcked => $composableBuilder(
    column: $table.lastServerSeqAcked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCursorsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastServerSeqAcked => $composableBuilder(
    column: $table.lastServerSeqAcked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCursorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCursorsTable> {
  $$SyncCursorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<int> get lastServerSeqAcked => $composableBuilder(
    column: $table.lastServerSeqAcked,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => column,
  );
}

class $$SyncCursorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCursorsTable,
          SyncCursor,
          $$SyncCursorsTableFilterComposer,
          $$SyncCursorsTableOrderingComposer,
          $$SyncCursorsTableAnnotationComposer,
          $$SyncCursorsTableCreateCompanionBuilder,
          $$SyncCursorsTableUpdateCompanionBuilder,
          (
            SyncCursor,
            BaseReferences<_$AppDatabase, $SyncCursorsTable, SyncCursor>,
          ),
          SyncCursor,
          PrefetchHooks Function()
        > {
  $$SyncCursorsTableTableManager(_$AppDatabase db, $SyncCursorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCursorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCursorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCursorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tenantId = const Value.absent(),
                Value<int> lastServerSeqAcked = const Value.absent(),
                Value<DateTime?> lastPullAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion(
                tenantId: tenantId,
                lastServerSeqAcked: lastServerSeqAcked,
                lastPullAt: lastPullAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tenantId,
                Value<int> lastServerSeqAcked = const Value.absent(),
                Value<DateTime?> lastPullAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCursorsCompanion.insert(
                tenantId: tenantId,
                lastServerSeqAcked: lastServerSeqAcked,
                lastPullAt: lastPullAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCursorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCursorsTable,
      SyncCursor,
      $$SyncCursorsTableFilterComposer,
      $$SyncCursorsTableOrderingComposer,
      $$SyncCursorsTableAnnotationComposer,
      $$SyncCursorsTableCreateCompanionBuilder,
      $$SyncCursorsTableUpdateCompanionBuilder,
      (
        SyncCursor,
        BaseReferences<_$AppDatabase, $SyncCursorsTable, SyncCursor>,
      ),
      SyncCursor,
      PrefetchHooks Function()
    >;
typedef $$FarmBlocksTableCreateCompanionBuilder =
    FarmBlocksCompanion Function({
      required String id,
      required String tenantId,
      required String farmId,
      required String name,
      Value<double> areaHa,
      Value<String?> cropType,
      Value<String> status,
      Value<String?> geometryGeojson,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$FarmBlocksTableUpdateCompanionBuilder =
    FarmBlocksCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> farmId,
      Value<String> name,
      Value<double> areaHa,
      Value<String?> cropType,
      Value<String> status,
      Value<String?> geometryGeojson,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$FarmBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $FarmBlocksTable> {
  $$FarmBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get areaHa => $composableBuilder(
    column: $table.areaHa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cropType => $composableBuilder(
    column: $table.cropType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geometryGeojson => $composableBuilder(
    column: $table.geometryGeojson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FarmBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $FarmBlocksTable> {
  $$FarmBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farmId => $composableBuilder(
    column: $table.farmId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get areaHa => $composableBuilder(
    column: $table.areaHa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cropType => $composableBuilder(
    column: $table.cropType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometryGeojson => $composableBuilder(
    column: $table.geometryGeojson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FarmBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $FarmBlocksTable> {
  $$FarmBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get farmId =>
      $composableBuilder(column: $table.farmId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get areaHa =>
      $composableBuilder(column: $table.areaHa, builder: (column) => column);

  GeneratedColumn<String> get cropType =>
      $composableBuilder(column: $table.cropType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get geometryGeojson => $composableBuilder(
    column: $table.geometryGeojson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$FarmBlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FarmBlocksTable,
          FarmBlock,
          $$FarmBlocksTableFilterComposer,
          $$FarmBlocksTableOrderingComposer,
          $$FarmBlocksTableAnnotationComposer,
          $$FarmBlocksTableCreateCompanionBuilder,
          $$FarmBlocksTableUpdateCompanionBuilder,
          (
            FarmBlock,
            BaseReferences<_$AppDatabase, $FarmBlocksTable, FarmBlock>,
          ),
          FarmBlock,
          PrefetchHooks Function()
        > {
  $$FarmBlocksTableTableManager(_$AppDatabase db, $FarmBlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FarmBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FarmBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FarmBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> farmId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> areaHa = const Value.absent(),
                Value<String?> cropType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> geometryGeojson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmBlocksCompanion(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                name: name,
                areaHa: areaHa,
                cropType: cropType,
                status: status,
                geometryGeojson: geometryGeojson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String farmId,
                required String name,
                Value<double> areaHa = const Value.absent(),
                Value<String?> cropType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> geometryGeojson = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FarmBlocksCompanion.insert(
                id: id,
                tenantId: tenantId,
                farmId: farmId,
                name: name,
                areaHa: areaHa,
                cropType: cropType,
                status: status,
                geometryGeojson: geometryGeojson,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FarmBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FarmBlocksTable,
      FarmBlock,
      $$FarmBlocksTableFilterComposer,
      $$FarmBlocksTableOrderingComposer,
      $$FarmBlocksTableAnnotationComposer,
      $$FarmBlocksTableCreateCompanionBuilder,
      $$FarmBlocksTableUpdateCompanionBuilder,
      (FarmBlock, BaseReferences<_$AppDatabase, $FarmBlocksTable, FarmBlock>),
      FarmBlock,
      PrefetchHooks Function()
    >;
typedef $$ObstaclesTableCreateCompanionBuilder =
    ObstaclesCompanion Function({
      required String id,
      required String tenantId,
      required String blockId,
      required String name,
      Value<String> type,
      required double locationLat,
      required double locationLng,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });
typedef $$ObstaclesTableUpdateCompanionBuilder =
    ObstaclesCompanion Function({
      Value<String> id,
      Value<String> tenantId,
      Value<String> blockId,
      Value<String> name,
      Value<String> type,
      Value<double> locationLat,
      Value<double> locationLng,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> clientSeq,
      Value<int> rowid,
    });

class $$ObstaclesTableFilterComposer
    extends Composer<_$AppDatabase, $ObstaclesTable> {
  $$ObstaclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locationLng => $composableBuilder(
    column: $table.locationLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ObstaclesTableOrderingComposer
    extends Composer<_$AppDatabase, $ObstaclesTable> {
  $$ObstaclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locationLng => $composableBuilder(
    column: $table.locationLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientSeq => $composableBuilder(
    column: $table.clientSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ObstaclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObstaclesTable> {
  $$ObstaclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get blockId =>
      $composableBuilder(column: $table.blockId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get locationLat => $composableBuilder(
    column: $table.locationLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get locationLng => $composableBuilder(
    column: $table.locationLng,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get clientSeq =>
      $composableBuilder(column: $table.clientSeq, builder: (column) => column);
}

class $$ObstaclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObstaclesTable,
          Obstacle,
          $$ObstaclesTableFilterComposer,
          $$ObstaclesTableOrderingComposer,
          $$ObstaclesTableAnnotationComposer,
          $$ObstaclesTableCreateCompanionBuilder,
          $$ObstaclesTableUpdateCompanionBuilder,
          (Obstacle, BaseReferences<_$AppDatabase, $ObstaclesTable, Obstacle>),
          Obstacle,
          PrefetchHooks Function()
        > {
  $$ObstaclesTableTableManager(_$AppDatabase db, $ObstaclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObstaclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObstaclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObstaclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> blockId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> locationLat = const Value.absent(),
                Value<double> locationLng = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObstaclesCompanion(
                id: id,
                tenantId: tenantId,
                blockId: blockId,
                name: name,
                type: type,
                locationLat: locationLat,
                locationLng: locationLng,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tenantId,
                required String blockId,
                required String name,
                Value<String> type = const Value.absent(),
                required double locationLat,
                required double locationLng,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> clientSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObstaclesCompanion.insert(
                id: id,
                tenantId: tenantId,
                blockId: blockId,
                name: name,
                type: type,
                locationLat: locationLat,
                locationLng: locationLng,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                clientSeq: clientSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ObstaclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObstaclesTable,
      Obstacle,
      $$ObstaclesTableFilterComposer,
      $$ObstaclesTableOrderingComposer,
      $$ObstaclesTableAnnotationComposer,
      $$ObstaclesTableCreateCompanionBuilder,
      $$ObstaclesTableUpdateCompanionBuilder,
      (Obstacle, BaseReferences<_$AppDatabase, $ObstaclesTable, Obstacle>),
      Obstacle,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  $$SyncNotesTableTableManager get syncNotes =>
      $$SyncNotesTableTableManager(_db, _db.syncNotes);
  $$SyncTagsTableTableManager get syncTags =>
      $$SyncTagsTableTableManager(_db, _db.syncTags);
  $$FarmsTableTableManager get farms =>
      $$FarmsTableTableManager(_db, _db.farms);
  $$StaffMembershipsTableTableManager get staffMemberships =>
      $$StaffMembershipsTableTableManager(_db, _db.staffMemberships);
  $$PartiesTableTableManager get parties =>
      $$PartiesTableTableManager(_db, _db.parties);
  $$EnterprisesTableTableManager get enterprises =>
      $$EnterprisesTableTableManager(_db, _db.enterprises);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$StoresTableTableManager get stores =>
      $$StoresTableTableManager(_db, _db.stores);
  $$InventoryItemsTableTableManager get inventoryItems =>
      $$InventoryItemsTableTableManager(_db, _db.inventoryItems);
  $$InventoryMovementsTableTableManager get inventoryMovements =>
      $$InventoryMovementsTableTableManager(_db, _db.inventoryMovements);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$SyncCursorsTableTableManager get syncCursors =>
      $$SyncCursorsTableTableManager(_db, _db.syncCursors);
  $$FarmBlocksTableTableManager get farmBlocks =>
      $$FarmBlocksTableTableManager(_db, _db.farmBlocks);
  $$ObstaclesTableTableManager get obstacles =>
      $$ObstaclesTableTableManager(_db, _db.obstacles);
}
