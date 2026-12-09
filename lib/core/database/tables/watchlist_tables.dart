import 'package:drift/drift.dart';

class Watchlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get position => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

class WatchlistItems extends Table {
  IntColumn get watchlistId =>
      integer().references(Watchlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get symbol => text()();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {watchlistId, symbol};
}
