import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/market/market_feed.dart';
import 'package:trading_app/core/market/quote.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/holdings/data/holdings_repository.dart';
import 'package:trading_app/features/holdings/domain/holding.dart';
import 'package:trading_app/features/holdings/domain/holdings_sort.dart';
import 'package:trading_app/features/holdings/presentation/cubit/holdings_cubit.dart';

class _MockHoldingsRepository extends Mock implements HoldingsRepository {}

class _MockFeed extends Mock implements MarketFeed {}

const _tcs = Holding(symbol: 'TCS', quantity: 2, costBasis: Money(200000));
const _infy = Holding(symbol: 'INFY', quantity: 1, costBasis: Money(90000));
const _ready = HoldingsState(
  status: HoldingsStatus.ready,
  positions: {'TCS': _tcs, 'INFY': _infy},
  orderedSymbols: ['INFY', 'TCS'],
);

void main() {
  late _MockHoldingsRepository repo;
  late _MockFeed feed;
  late StreamController<List<Holding>> holdings;
  late StreamController<void> ticks;
  late Map<String, Money> prices;

  setUp(() {
    repo = _MockHoldingsRepository();
    feed = _MockFeed();
    holdings = StreamController<List<Holding>>();
    ticks = StreamController<void>.broadcast();
    prices = {'TCS': const Money(90000), 'INFY': const Money(92000)};
    when(repo.watch).thenAnswer((_) => holdings.stream);
    when(() => feed.ticks).thenAnswer((_) => ticks.stream);
    for (final symbol in prices.keys) {
      when(() => feed.snapshot(symbol)).thenAnswer(
        (_) => Quote(
          symbol: symbol,
          ltp: prices[symbol]!,
          prevClose: const Money(100000),
          change: const Money(0),
          changePct: 0,
          direction: QuoteDirection.flat,
          seq: 0,
        ),
      );
    }
  });

  tearDown(() async {
    await holdings.close();
    await ticks.close();
  });

  blocTest<HoldingsCubit, HoldingsState>(
    'reranks live by P&L and value, emits only rank changes, and keeps symbol sort static',
    build: () => HoldingsCubit(repo, feed),
    act: (cubit) async {
      cubit.load();
      cubit.setVisible(true);
      holdings.add([_tcs, _infy]);
      await Future<void>.delayed(Duration.zero);

      prices['TCS'] = const Money(110000);
      ticks.add(null);
      expect(cubit.state.orderedSymbols, ['INFY', 'TCS']);
      await Future<void>.delayed(const Duration(milliseconds: 330));

      prices['TCS'] = const Money(110100);
      ticks.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 330));

      cubit.setSort(HoldingsSort.currentValue);
      prices['INFY'] = const Money(230000);
      ticks.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 330));
      cubit.setSort(HoldingsSort.symbol);

      clearInteractions(feed);
      prices['TCS'] = const Money(250000);
      ticks.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 330));
    },
    expect: () => [
      const HoldingsState(),
      _ready,
      _ready.copyWith(orderedSymbols: ['TCS', 'INFY']),
      _ready.copyWith(
        sort: HoldingsSort.currentValue,
        orderedSymbols: ['TCS', 'INFY'],
      ),
      _ready.copyWith(sort: HoldingsSort.currentValue),
      _ready.copyWith(sort: HoldingsSort.symbol),
    ],
    verify: (_) {
      verifyNever(() => feed.snapshot('TCS'));
      verifyNever(() => feed.snapshot('INFY'));
    },
  );
}
