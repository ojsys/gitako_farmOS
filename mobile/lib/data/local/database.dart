import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../sync/outbox_dao.dart';

part 'database.g.dart';

/// Local SQLite database. Mirrors the server schema for offline-first read/write.
///
/// Sync conventions every domain table follows:
/// - PK is a UUIDv7 string (matches the server).
/// - `tenantId` scopes every row to a Farm.
/// - `updatedAt` is an ISO8601 string driving last-write-wins on push.
/// - `deletedAt` (nullable ISO8601) is the local tombstone.
/// - `clientSeq` carries the device-local sequence for the last write.
@DataClassName('OutboxEntry')
class OutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get targetTable => text().named('table')();
  TextColumn get rowId => text()();
  TextColumn get op => text()(); // 'insert' | 'update' | 'delete'
  TextColumn get payloadJson => text()();
  IntColumn get clientSeq => integer()();
  TextColumn get baseUpdatedAt => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get queuedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SyncNote')
class SyncNotes extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'sync_note';
}

@DataClassName('SyncTag')
class SyncTags extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant('green'))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'sync_tag';
}

@DataClassName('SyncCursor')
class SyncCursors extends Table {
  TextColumn get tenantId => text()();
  IntColumn get lastServerSeqAcked => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastPullAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {tenantId};
}

@DriftDatabase(
  tables: [OutboxEntries, SyncNotes, SyncTags, SyncCursors],
  daos: [OutboxDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'gitako'));

  /// Test constructor — pass a custom executor (e.g. `NativeDatabase.memory()`).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}
