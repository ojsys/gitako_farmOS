import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitako_mobile/data/local/database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('enqueue + pending + delete roundtrip', () async {
    final dao = db.outboxDao;

    expect(await dao.count(), 0);

    final id = await dao.enqueue(
      table: 'sync_note',
      rowId: 'row-1',
      op: 'insert',
      payload: {'title': 'Hello'},
      clientSeq: 1,
    );
    expect(await dao.count(), 1);

    final pending = await dao.pending();
    expect(pending.length, 1);
    expect(pending.first.targetTable, 'sync_note');
    expect(pending.first.op, 'insert');
    expect(pending.first.payloadJson, contains('Hello'));

    await dao.deleteById(id);
    expect(await dao.count(), 0);
  });

  test('FIFO ordering by insertion', () async {
    final dao = db.outboxDao;
    for (var i = 0; i < 5; i++) {
      await dao.enqueue(
        table: 'sync_note',
        rowId: 'row-$i',
        op: 'insert',
        payload: {'i': i},
        clientSeq: i,
      );
    }
    final rows = await dao.pending();
    expect(rows.map((r) => r.rowId).toList(),
        ['row-0', 'row-1', 'row-2', 'row-3', 'row-4']);
  });

  test('incrementAttempts bumps the counter', () async {
    final dao = db.outboxDao;
    final id = await dao.enqueue(
      table: 'sync_note', rowId: 'row-1', op: 'insert',
      payload: {}, clientSeq: 1,
    );
    await dao.incrementAttempts(id);
    await dao.incrementAttempts(id);
    final rows = await dao.pending();
    expect(rows.single.attempts, 2);
  });

  test('watchCount emits on changes', () async {
    final dao = db.outboxDao;
    final stream = dao.watchCount();

    final emissions = <int>[];
    final sub = stream.listen(emissions.add);

    // Let the initial emission flush.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await dao.enqueue(
      table: 'sync_note', rowId: 'row-1', op: 'insert',
      payload: {}, clientSeq: 1,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(emissions.last, 1);
    await sub.cancel();
  });
}
