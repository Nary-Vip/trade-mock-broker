import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/features/watchlist/data/watchlist_repository.dart';
import 'package:trading_app/features/watchlist/domain/watchlist.dart';
import 'package:trading_app/features/watchlist/presentation/cubit/watchlist_cubit.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

const _first = Watchlist(id: 1, name: 'Primary', symbols: ['TCS', 'INFY']);
const _second = Watchlist(id: 2, name: 'Other', symbols: []);
const _ready = WatchlistState(
  status: WatchlistStatus.ready,
  lists: [_first, _second],
  selectedId: 1,
);

void main() {
  late _MockWatchlistRepository repo;
  late StreamController<List<Watchlist>> changes;

  setUp(() {
    repo = _MockWatchlistRepository();
    changes = StreamController<List<Watchlist>>();
    when(repo.watchAll).thenAnswer((_) => changes.stream);
  });

  tearDown(() async {
    await changes.close();
  });

  blocTest<WatchlistCubit, WatchlistState>(
    'uses the next available watchlist when the active list is deleted',
    build: () => WatchlistCubit(repo),
    act: (cubit) async {
      cubit.load();
      changes.add([_first, _second]);
      await Future<void>.delayed(Duration.zero);
      cubit.select(2);
      changes.add([_first]);
    },
    expect: () => [
      const WatchlistState(),
      _ready,
      _ready.copyWith(selectedId: 2),
      _ready.copyWith(lists: [_first]),
    ],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'selects a created watchlist after the repository publishes it',
    setUp: () {
      when(() => repo.create('New list')).thenAnswer((_) async => 2);
    },
    build: () => WatchlistCubit(repo),
    act: (cubit) async {
      cubit.load();
      changes.add([_first]);
      await Future<void>.delayed(Duration.zero);
      await cubit.create('New list');
      changes.add([_first, _second.copyWith(name: 'New list')]);
    },
    verify: (cubit) => expect(cubit.state.selected?.name, 'New list'),
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'restores the removed stock in its original position if saving fails',
    setUp: () {
      when(() => repo.removeStock(1, 'TCS')).thenAnswer((_) async {
        throw StateError('Write failed');
      });
    },
    build: () => WatchlistCubit(repo),
    act: (cubit) async {
      cubit.load();
      changes.add([_first, _second]);
      await Future<void>.delayed(Duration.zero);
      expect(await cubit.removeStock(1, 'TCS'), isFalse);
    },
    expect: () => [
      const WatchlistState(),
      _ready,
      _ready.copyWith(
        saving: true,
        lists: [
          _first.copyWith(symbols: ['INFY']),
          _second,
        ],
      ),
      _ready.copyWith(saveError: 'Could not remove TCS.'),
    ],
    errors: () => [isA<StateError>()],
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'updates the order immediately and rolls it back if saving fails',
    setUp: () {
      when(() => repo.reorderStocks(1, ['INFY', 'TCS']))
          .thenThrow(StateError('Write failed'));
    },
    build: () => WatchlistCubit(repo),
    act: (cubit) async {
      cubit.load();
      changes.add([_first, _second]);
      await Future<void>.delayed(Duration.zero);
      await cubit.reorder(1, 0, 1);
    },
    expect: () => [
      const WatchlistState(),
      _ready,
      _ready.copyWith(
        saving: true,
        lists: [
          _first.copyWith(symbols: ['INFY', 'TCS']),
          _second,
        ],
      ),
      _ready.copyWith(saveError: 'Could not reorder the stocks.'),
    ],
    errors: () => [isA<StateError>()],
  );
}
