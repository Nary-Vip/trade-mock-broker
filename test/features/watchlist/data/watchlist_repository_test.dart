import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/database/app_database.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository.dart';

void main() {
  test(
    'watches multiple lists and persists names, stock order, and removals',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'watchlists_test_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('trading.sqlite'));
      final db = AppDatabase(NativeDatabase(file));
      int firstId;
      int secondId;

      try {
        final repo = WatchlistRepository(db);
        final initial = (await repo.watchAll().first).single;
        firstId = initial.id;
        expect(initial.symbols, isEmpty);

        secondId = await repo.create(' Growth ');
        await repo.rename(secondId, 'Tech');
        await repo.addStocks(firstId, ['TCS', 'INFY', 'RELIANCE', 'TCS']);
        await repo.addStocks(secondId, ['TCS']);
        await repo.reorderStocks(firstId, ['RELIANCE', 'TCS', 'INFY']);
        await repo.removeStock(firstId, 'TCS');

        final lists = await repo.watchAll().first;
        expect(lists.map((list) => list.id), [firstId, secondId]);
        expect(lists.first.symbols, ['RELIANCE', 'INFY']);
        expect(lists.last.name, 'Tech');
        expect(lists.last.symbols, ['TCS']);
      } finally {
        await db.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final repo = WatchlistRepository(reopened);
      final restored = await repo.watchAll().first;
      expect(restored.map((list) => list.id), [firstId, secondId]);
      expect(restored.first.symbols, ['RELIANCE', 'INFY']);
      expect(restored.last.name, 'Tech');
      expect(restored.last.symbols, ['TCS']);

      await repo.delete(firstId);
      expect((await repo.watchAll().first).single.id, secondId);
      expect(
        (await reopened.select(reopened.watchlistItems).get())
            .single
            .watchlistId,
        secondId,
      );
      await repo.delete(secondId);
      expect(await repo.watchAll().first, isEmpty);
    },
  );

  test(
    'rejects invalid batches and stale orders without changing the list',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = WatchlistRepository(db);
      final id = (await repo.watchAll().first).single.id;

      await expectLater(repo.create('   '), throwsArgumentError);
      await expectLater(
        repo.addStocks(id, ['TCS', 'UNKNOWN']),
        throwsArgumentError,
      );
      expect((await repo.watchAll().first).single.symbols, isEmpty);

      await repo.addStocks(id, ['TCS', 'INFY']);
      await expectLater(
        repo.reorderStocks(id, ['TCS', 'TCS']),
        throwsStateError,
      );
      await expectLater(repo.reorderStocks(id, ['INFY']), throwsStateError);
      expect((await repo.watchAll().first).single.symbols, ['TCS', 'INFY']);
    },
  );
}
