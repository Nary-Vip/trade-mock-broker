import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tables/trading_tables.dart';
import 'tables/watchlist_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Watchlists, WatchlistItems, Wallet, Holdings, Orders])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.open()
    : this(
        driftDatabase(
          name: 'trading',
          native: const DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
          ),
        ),
      );

  static const walletId = 1;
  static const startingBalancePaise = 100000000;
  static const initialWatchlistName = 'My Watchlist';

  @override
  int get schemaVersion => 1;

  Future<void> initialize() async {
    await customSelect('SELECT 1').get();
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await batch((batch) {
        batch.insert(
          wallet,
          WalletCompanion.insert(
            id: const Value(walletId),
            balancePaise: startingBalancePaise,
          ),
        );
        batch.insert(
          watchlists,
          WatchlistsCompanion.insert(
            name: initialWatchlistName,
            position: 0,
            createdAt: DateTime.now(),
          ),
        );
      });
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
