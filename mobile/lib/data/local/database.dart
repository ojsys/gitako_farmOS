import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../sync/outbox_dao.dart';

part 'database.g.dart';

/// Local SQLite database. Mirrors the server schema for offline-first read/write.
///
/// Every domain table follows the sync conventions:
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

// ---------- Spike toy tables (kept so existing sync tests still pass) ----------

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

// ---------- Real domain tables ----------

@DataClassName('Farm')
class Farms extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ownerUserId => text()();
  RealColumn get locationLat => real().nullable()();
  RealColumn get locationLng => real().nullable()();
  TextColumn get boundaryGeojson => text().nullable()();
  TextColumn get addressText => text().withDefault(const Constant(''))();
  TextColumn get region => text().withDefault(const Constant(''))();
  TextColumn get modulesEnabledJson => text().withDefault(const Constant('[]'))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'farms_farm';
}

@DataClassName('StaffMembership')
class StaffMemberships extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get farmId => text()();
  TextColumn get role => text()();
  TextColumn get userPhone => text().withDefault(const Constant(''))();
  TextColumn get userName => text().withDefault(const Constant(''))();
  TextColumn get invitedAt => text()();
  TextColumn get acceptedAt => text().nullable()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'farms_staffmembership';
}

@DataClassName('Party')
class Parties extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get name => text()();
  TextColumn get kind => text()(); // 'supplier' | 'buyer' | 'vet' | 'officer'
  TextColumn get contactJson => text().withDefault(const Constant('{}'))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'farms_party';
}

// ---------- Activity (Recording) ----------

@DataClassName('Enterprise')
class Enterprises extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get farmId => text()();
  TextColumn get type => text()(); // 'crop_cycle' | 'flock'
  TextColumn get name => text()();
  TextColumn get lifecycleState => text().withDefault(const Constant('planned'))();
  TextColumn get startDate => text().nullable()();
  TextColumn get endDate => text().nullable()();
  TextColumn get attrsJson => text().withDefault(const Constant('{}'))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'enterprises_enterprise';
}

@DataClassName('Activity')
class Activities extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get enterpriseId => text()();
  TextColumn get type => text()();
  TextColumn get actorUserId => text().nullable()();
  TextColumn get performedByUserId => text().nullable()();
  TextColumn get performedByLabel => text().withDefault(const Constant(''))();
  TextColumn get occurredAt => text()();
  TextColumn get weather => text().withDefault(const Constant(''))();
  RealColumn get gpsLat => real().nullable()();
  RealColumn get gpsLng => real().nullable()();
  TextColumn get photoKeysJson => text().withDefault(const Constant('[]'))();
  IntColumn get costKobo => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get attrsJson => text().withDefault(const Constant('{}'))();
  TextColumn get approvedAt => text().nullable()();
  TextColumn get approvedBy => text().nullable()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'activities_activity';
}

@DataClassName('Store')
class Stores extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get farmId => text()();
  TextColumn get name => text()();
  TextColumn get locationNote => text().withDefault(const Constant(''))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'inventory_store';
}

@DataClassName('InventoryItem')
class InventoryItems extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get farmId => text()();
  TextColumn get name => text()();
  TextColumn get category => text().withDefault(const Constant('other'))();
  TextColumn get unit => text().withDefault(const Constant('unit'))();
  TextColumn get valuationMethod => text().withDefault(const Constant('weighted_avg'))();
  RealColumn get reorderLevel => real().withDefault(const Constant(0))();
  TextColumn get sku => text().withDefault(const Constant(''))();
  // Snapshot computed on pull so list screens don't have to aggregate locally.
  RealColumn get onHand => real().withDefault(const Constant(0))();
  IntColumn get valueKobo => integer().withDefault(const Constant(0))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'inventory_inventoryitem';
}

@DataClassName('InventoryMovement')
class InventoryMovements extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get itemId => text()();
  TextColumn get storeId => text()();
  TextColumn get op => text()(); // receipt | issue | transfer | adjustment
  RealColumn get qty => real()();
  IntColumn get unitCostKobo => integer().withDefault(const Constant(0))();
  TextColumn get refActivityId => text().nullable()();
  TextColumn get transferPairId => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get occurredAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'inventory_inventorymovement';
}

@DataClassName('Account')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get farmId => text()();
  TextColumn get type => text().withDefault(const Constant('cash'))();
  TextColumn get name => text()();
  IntColumn get openingBalanceKobo => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('NGN'))();
  // Snapshot from server. Local writes update optimistically; pull refreshes.
  IntColumn get balanceKobo => integer().withDefault(const Constant(0))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'finance_account';
}

@DataClassName('Transaction')
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get farmId => text()();
  TextColumn get accountId => text()();
  TextColumn get kind => text()(); // income | expense | transfer
  IntColumn get amountKobo => integer()(); // signed
  TextColumn get partyId => text().nullable()();
  TextColumn get enterpriseId => text().nullable()();
  TextColumn get enterpriseName => text().withDefault(const Constant(''))();
  TextColumn get activityId => text().nullable()();
  TextColumn get refInventoryMovementId => text().nullable()();
  TextColumn get receiptKey => text().withDefault(const Constant(''))();
  TextColumn get postedAt => text()();
  TextColumn get reversalOfId => text().nullable()();
  TextColumn get transferPairId => text().nullable()();
  TextColumn get description => text().withDefault(const Constant(''))();
  /// How many times the farmer has corrected this entry. Edits are capped at 4
  /// so the audit trail stays meaningful (delete is always allowed).
  IntColumn get editCount => integer().withDefault(const Constant(0))();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'finance_transaction';
}

@DataClassName('FarmBlock')
class FarmBlocks extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get farmId => text()();
  TextColumn get name => text()();
  RealColumn get areaHa => real().withDefault(const Constant(0))();
  TextColumn get cropType => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('good'))(); // 'good' | 'check' | 'urgent'
  TextColumn get geometryGeojson => text().nullable()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'farms_farmblock';
}

@DataClassName('Obstacle')
class Obstacles extends Table {
  TextColumn get id => text()();
  TextColumn get tenantId => text()();
  TextColumn get blockId => text()();
  TextColumn get name => text()();
  TextColumn get type => text().withDefault(const Constant('other'))(); // 'tree' | 'rock' | 'well'
  RealColumn get locationLat => real()();
  RealColumn get locationLng => real()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  IntColumn get clientSeq => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  String get tableName => 'farms_obstacle';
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
  tables: [
    OutboxEntries,
    SyncNotes,
    SyncTags,
    Farms,
    StaffMemberships,
    Parties,
    Enterprises,
    Activities,
    Stores,
    InventoryItems,
    InventoryMovements,
    Accounts,
    Transactions,
    SyncCursors,
    FarmBlocks,
    Obstacles,
  ],
  daos: [OutboxDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'gitako'));

  /// Test constructor — pass a custom executor (e.g. `NativeDatabase.memory()`).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(farms);
            await m.createTable(staffMemberships);
            await m.createTable(enterprises);
            await m.createTable(activities);
          }
          if (from < 3) {
            // v2 → v3: add weather column to existing activities table.
            await customStatement(
              "ALTER TABLE activities_activity ADD COLUMN weather TEXT NOT NULL DEFAULT ''",
            );
          }
          if (from < 4) {
            // v3 → v4: add performed-by columns. Defaults so existing rows
            // attribute to the recorder until the next sync overwrites them.
            await customStatement(
              "ALTER TABLE activities_activity ADD COLUMN performed_by_user_id TEXT",
            );
            await customStatement(
              "ALTER TABLE activities_activity ADD COLUMN performed_by_label TEXT NOT NULL DEFAULT ''",
            );
          }
          if (from < 5) {
            // v4 → v5: add inventory tables.
            await m.createTable(stores);
            await m.createTable(inventoryItems);
            await m.createTable(inventoryMovements);
          }
          if (from < 6) {
            // v5 → v6: add finance tables.
            await m.createTable(accounts);
            await m.createTable(transactions);
          }
          if (from < 7) {
            // v6 → v7: add farm block tables.
            await m.createTable(farmBlocks);
            await m.createTable(obstacles);
          }
          if (from < 8) {
            // v7 → v8: track how many times a transaction has been edited.
            await customStatement(
              "ALTER TABLE finance_transaction ADD COLUMN edit_count INTEGER NOT NULL DEFAULT 0",
            );
          }
          if (from < 9) {
            // v8 → v9: add parties table.
            await m.createTable(parties);
          }
        },
      );

  /// Wipe all per-user data. Called on sign-out so the next user signing in
  /// on this device starts with a clean slate and pulls only their own data
  /// from the server.
  Future<void> wipeUserData() async {
    await transaction(() async {
      await delete(transactions).go();
      await delete(accounts).go();
      await delete(inventoryMovements).go();
      await delete(inventoryItems).go();
      await delete(stores).go();
      await delete(activities).go();
      await delete(enterprises).go();
      await delete(staffMemberships).go();
      await delete(farms).go();
      await delete(syncNotes).go();
      await delete(syncTags).go();
      await delete(outboxEntries).go();
      await delete(syncCursors).go();
      await delete(farmBlocks).go();
      await delete(obstacles).go();
    });
  }
}
