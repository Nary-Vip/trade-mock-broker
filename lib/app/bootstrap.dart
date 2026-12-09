import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/market/market_feed.dart';
import '../core/market/mock_market_feed.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_button.dart';
import '../core/widgets/empty_state.dart';
import '../features/holdings/data/holdings_repository.dart';
import '../features/trading/data/trading_repository.dart';
import '../features/watchlist/data/watchlist_repository.dart';
import 'app.dart';
import 'router.dart';

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  final _router = createRouter();
  final MarketFeed _feed = MockMarketFeed();
  late final AppLifecycleListener _lifecycle;
  late AppDatabase _database;
  late WatchlistRepository _watchlists;
  late TradingRepository _trading;
  late HoldingsRepository _holdings;
  late Future<void> _ready;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _updateFeed);
    _updateFeed(WidgetsBinding.instance.lifecycleState);
    _openDatabase();
  }

  void _updateFeed(AppLifecycleState? state) {
    if (state == null || state == AppLifecycleState.resumed) {
      _feed.start();
    } else {
      _feed.pause();
    }
  }

  void _openDatabase() {
    _database = _createDatabase();
    _ready = _database.initialize();
  }

  AppDatabase _createDatabase() {
    final database = AppDatabase.open();
    _watchlists = WatchlistRepository(database);
    _trading = TradingRepository(database, _feed);
    _holdings = HoldingsRepository(database);
    return database;
  }

  void _retry() {
    if (_retrying) return;
    _retrying = true;
    setState(() => _ready = _reopenDatabase());
  }

  Future<void> _reopenDatabase() async {
    try {
      await _database.close();
      if (!mounted) return;
      _database = _createDatabase();
      await _database.initialize();
    } finally {
      _retrying = false;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _feed.dispose();
    _router.dispose();
    unawaited(_database.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      if (!snapshot.hasError &&
          snapshot.connectionState == ConnectionState.done) {
        return MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AppDatabase>.value(value: _database),
            RepositoryProvider<MarketFeed>.value(value: _feed),
            RepositoryProvider<WatchlistRepository>.value(value: _watchlists),
            RepositoryProvider<TradingRepository>.value(value: _trading),
            RepositoryProvider<HoldingsRepository>.value(value: _holdings),
          ],
          child: TradingApp(router: _router),
        );
      }

      return MaterialApp(
        title: TradingApp.title,
        theme: AppTheme.dark,
        home: Scaffold(
          body:
              snapshot.hasError &&
                  snapshot.connectionState == ConnectionState.done
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: EmptyState(
                    icon: Icons.error_outline,
                    message: 'Could not open your trading data.',
                    action: AppButton(label: 'Try again', onPressed: _retry),
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Opening trading data',
                  ),
                ),
        ),
      );
    },
  );
}
