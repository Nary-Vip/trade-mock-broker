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
    'reports a database load error and enters the failure state',
    build: () => WatchlistCubit(repo),
    act: (cubit) {
      cubit.load();
      changes.addError(StateError('Read failed'));
    },
    expect: () => [
      const WatchlistState(),
      const WatchlistState(status: WatchlistStatus.failure),
    ],
    errors: () => [isA<StateError>()],
  );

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
    'keeps a list the user chose while creation was pending',
    build: () => WatchlistCubit(repo),
    act: (cubit) async {
      final pendingCreate = Completer<int>();
      when(() => repo.create('New list'))
          .thenAnswer((_) => pendingCreate.future);
      cubit.load();
      changes.add([_first, _second]);
      await Future<void>.delayed(Duration.zero);
      final create = cubit.create('New list');
      cubit.select(2);
      pendingCreate.complete(3);
      await create;
      changes.add([
        _first,
        _second,
        const Watchlist(id: 3, name: 'New list', symbols: []),
      ]);
    },
    verify: (cubit) => expect(cubit.state.selected, _second),
  );

  blocTest<WatchlistCubit, WatchlistState>(
    'a failed swipe restores its row without undoing changes to another list',
    build: () => WatchlistCubit(repo),
    act: (cubit) async {
      final pendingRemoval = Completer<void>();
      final otherWithStock = _second.copyWith(symbols: ['RELIANCE']);
      when(() => repo.removeStock(1, 'TCS'))
          .thenAnswer((_) => pendingRemoval.future);
      when(() => repo.removeStock(2, 'RELIANCE')).thenAnswer((_) async {
        changes.add([_first, _second]);
      });
      cubit.load();
      changes.add([_first, otherWithStock]);
      await Future<void>.delayed(Duration.zero);
      final firstRemoval = cubit.removeStock(1, 'TCS');
      expect(cubit.state.selected?.symbols, ['INFY']);
      cubit.select(2);
      expect(await cubit.removeStock(2, 'RELIANCE'), isTrue);
      expect(cubit.state.selected?.symbols, isEmpty);
      pendingRemoval.completeError(StateError('Write failed'));
      expect(await firstRemoval, isFalse);
    },
    verify: (cubit) {
      expect(
        cubit.state,
        _ready.copyWith(selectedId: 2, saveError: 'Could not remove TCS.'),
      );
    },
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
        lists: [
          _first.copyWith(symbols: ['INFY', 'TCS']),
          _second,
        ],
      ),
      _ready.copyWith(
        lists: [
          _first.copyWith(symbols: ['INFY', 'TCS']),
          _second,
        ],
        saveError: 'Could not reorder the stocks.',
      ),
      _ready.copyWith(saveError: 'Could not reorder the stocks.'),
    ],
    errors: () => [isA<StateError>()],
  );
}
