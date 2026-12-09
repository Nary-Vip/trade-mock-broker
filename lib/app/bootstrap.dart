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
  const AppBootstrap({this.openDatabase = AppDatabase.open, super.key});

  final AppDatabase Function() openDatabase;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  final _router = createRouter();
  final MarketFeed _feed = MockMarketFeed();
  late final AppLifecycleListener _lifecycle;
  AppDatabase? _database;
  late Future<void> _ready;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _updateFeed);
    _updateFeed(WidgetsBinding.instance.lifecycleState);
    _ready = _openDatabase();
  }

  void _updateFeed(AppLifecycleState? state) {
    if (state == null || state == AppLifecycleState.resumed) {
      _feed.start();
    } else {
      _feed.pause();
    }
  }

  Future<void> _openDatabase() async {
    final database = widget.openDatabase();
    _database = database;
    await database.initialize();
  }

  void _retry() {
    if (_retrying) return;
    _retrying = true;
    final retry = _reopenDatabase();
    setState(() {
      _ready = retry;
    });
  }

  Future<void> _reopenDatabase() async {
    try {
      final previous = _database;
      _database = null;
      await previous?.close();
      if (mounted) await _openDatabase();
    } finally {
      _retrying = false;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _feed.dispose();
    _router.dispose();
    unawaited(_database?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      final database = _database;
      if (database != null &&
          !snapshot.hasError &&
          snapshot.connectionState == ConnectionState.done) {
        return MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AppDatabase>.value(value: database),
            RepositoryProvider<MarketFeed>.value(value: _feed),
            RepositoryProvider(create: (_) => WatchlistRepository(database)),
            RepositoryProvider(
              create: (_) => TradingRepository(database, _feed),
            ),
            RepositoryProvider(create: (_) => HoldingsRepository(database)),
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
