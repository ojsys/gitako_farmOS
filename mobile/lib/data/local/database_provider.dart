import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database.dart';

/// Process-wide singleton for the Drift database.
/// Tests override with `databaseProvider.overrideWith(...)`.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
