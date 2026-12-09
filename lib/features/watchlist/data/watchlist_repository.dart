import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' hide Watchlist;
import '../../../core/market/stock_catalog.dart';
import '../domain/watchlist.dart';

class WatchlistRepository {
  WatchlistRepository(this._db);

  final AppDatabase _db;

  Stream<List<Watchlist>> watchAll() {
    final lists = _db.watchlists;
    final items = _db.watchlistItems;
    final query =
        _db.select(lists).join([
          leftOuterJoin(items, items.watchlistId.equalsExp(lists.id)),
        ])..orderBy([
          OrderingTerm.asc(lists.position),
          OrderingTerm.asc(lists.id),
          OrderingTerm.asc(items.position),
          OrderingTerm.asc(items.symbol),
        ]);

    return query.watch().map((rows) {
      final grouped = <int, ({String name, List<String> symbols})>{};
      for (final row in rows) {
        final list = row.readTable(lists);
        final entry = grouped.putIfAbsent(
          list.id,
          () => (name: list.name, symbols: <String>[]),
        );
        final item = row.readTableOrNull(items);
        if (item != null) entry.symbols.add(item.symbol);
      }
      return [
        for (final MapEntry(:key, :value) in grouped.entries)
          Watchlist(id: key, name: value.name, symbols: value.symbols),
      ];
    });
  }

  Future<int> create(String name) => _db.transaction(() async {
    final last =
        await (_db.select(_db.watchlists)
              ..orderBy([(row) => OrderingTerm.desc(row.position)])
              ..limit(1))
            .getSingleOrNull();
    return _db
        .into(_db.watchlists)
        .insert(
          WatchlistsCompanion.insert(
            name: _validatedName(name),
            position: (last?.position ?? -1) + 1,
            createdAt: DateTime.now(),
          ),
        );
  });

  Future<void> rename(int id, String name) async {
    await (_db.update(_db.watchlists)..where((row) => row.id.equals(id))).write(
      WatchlistsCompanion(name: Value(_validatedName(name))),
    );
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.watchlists)..where((row) => row.id.equals(id))).go();
  }

  Future<void> addStocks(int id, Iterable<String> symbols) =>
      _db.transaction(() async {
        final current = await _items(id).get();
        final added = current.map((item) => item.symbol).toSet();
        final inserts = <WatchlistItemsCompanion>[];
        var position = (current.lastOrNull?.position ?? -1) + 1;
        for (final symbol in symbols) {
          if (!StockCatalog.contains(symbol)) {
            throw ArgumentError.value(symbol, 'symbol', 'Unknown stock');
          }
          if (!added.add(symbol)) continue;
          inserts.add(
            WatchlistItemsCompanion.insert(
              watchlistId: id,
              symbol: symbol,
              position: position++,
            ),
          );
        }
        if (inserts.isNotEmpty) {
          await _db.batch(
            (batch) => batch.insertAll(_db.watchlistItems, inserts),
          );
        }
      });

  Future<void> removeStock(int id, String symbol) async {
    await (_db.delete(_db.watchlistItems)..where(
          (row) => row.watchlistId.equals(id) & row.symbol.equals(symbol),
        ))
        .go();
  }

  Future<void> reorderStocks(int id, List<String> symbols) =>
      _db.transaction(() async {
        final current = await _items(id).get();
        final requested = symbols.toSet();
        if (symbols.length != current.length ||
            requested.length != symbols.length ||
            current.any((item) => !requested.contains(item.symbol))) {
          throw StateError('Reorder must contain the current watchlist stocks');
        }
        await _db.batch((batch) {
          for (final (position, symbol) in symbols.indexed) {
            batch.update(
              _db.watchlistItems,
              WatchlistItemsCompanion(position: Value(position)),
              where: (row) =>
                  row.watchlistId.equals(id) & row.symbol.equals(symbol),
            );
          }
        });
      });

  SimpleSelectStatement<$WatchlistItemsTable, WatchlistItem> _items(int id) =>
      _db.select(_db.watchlistItems)
        ..where((row) => row.watchlistId.equals(id))
        ..orderBy([
          (row) => OrderingTerm.asc(row.position),
          (row) => OrderingTerm.asc(row.symbol),
        ]);

  String _validatedName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('A watchlist name is required');
    return trimmed;
  }
}
