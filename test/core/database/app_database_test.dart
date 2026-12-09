import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/database/app_database.dart';

void main() {
  test('creates and seeds once, preserving changes on reopen', () async {
    final directory = await Directory.systemTemp.createTemp('trading_test_');
    addTearDown(() => directory.delete(recursive: true));
    final file = File.fromUri(directory.uri.resolve('trading.sqlite'));

    final first = AppDatabase(NativeDatabase(file));
    try {
      await first.initialize();
      final wallet = await first.select(first.wallet).getSingle();
      final watchlist = await first.select(first.watchlists).getSingle();
      expect(wallet.id, AppDatabase.walletId);
      expect(wallet.balancePaise, 100000000);
      expect(watchlist.name, 'My Watchlist');
      expect(await first.select(first.watchlistItems).get(), isEmpty);
      expect(await first.select(first.holdings).get(), isEmpty);
      expect(await first.select(first.orders).get(), isEmpty);
      await first
          .update(first.wallet)
          .write(const WalletCompanion(balancePaise: Value(99500000)));
      await first.delete(first.watchlists).go();
    } finally {
      await first.close();
    }

    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final wallet = await reopened.select(reopened.wallet).getSingle();
    expect(wallet.balancePaise, 99500000);
    expect(await reopened.select(reopened.watchlists).get(), isEmpty);
  });
}
