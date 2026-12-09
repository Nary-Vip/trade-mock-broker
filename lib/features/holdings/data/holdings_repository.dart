import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' hide Holding;
import '../../../core/money/money.dart';
import '../domain/holding.dart';

class HoldingsRepository {
  HoldingsRepository(this._db);

  final AppDatabase _db;

  Stream<List<Holding>> watch() {
    final query = _db.select(_db.holdings)
      ..where((row) => row.qty.isBiggerThanValue(0))
      ..orderBy([(row) => OrderingTerm.asc(row.symbol)]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          Holding(
            symbol: row.symbol,
            quantity: row.qty,
            costBasis: Money(row.totalCostPaise),
          ),
      ],
    );
  }
}
