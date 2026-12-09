import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/watchlist_repository.dart';
import '../../domain/watchlist.dart';

part 'watchlist_cubit.freezed.dart';

enum WatchlistStatus { loading, ready, failure }

@freezed
abstract class WatchlistState with _$WatchlistState {
  const WatchlistState._();

  const factory WatchlistState({
    @Default(WatchlistStatus.loading) WatchlistStatus status,
    @Default(<Watchlist>[]) List<Watchlist> lists,
    int? selectedId,
    String? saveError,
  }) = _WatchlistState;

  Watchlist? get selected =>
      lists.where((list) => list.id == selectedId).firstOrNull ??
      lists.firstOrNull;
}

class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit(this._repository) : super(const WatchlistState());

  final WatchlistRepository _repository;
  StreamSubscription<List<Watchlist>>? _subscription;
  int? _pendingSelection;
  List<Watchlist> _storedLists = const [];
  // Only reorder and removal need to preview a different set of symbols.
  final _stockWrites = <int, List<String>?>{};

  List<Watchlist> get _visibleLists {
    if (_stockWrites.isEmpty) return _storedLists;
    return [
      for (final list in _storedLists)
        if (_stockWrites[list.id] case final symbols?)
          list.copyWith(symbols: symbols)
        else
          list,
    ];
  }

  void load() {
    unawaited(_subscription?.cancel());
    emit(state.copyWith(status: WatchlistStatus.loading));
    _subscription = _repository.watchAll().listen(
      (lists) {
        _storedLists = lists;
        final selectedId = _pendingSelection ?? state.selectedId;
        final exists = lists.any((list) => list.id == selectedId);
        if (exists) _pendingSelection = null;
        emit(
          state.copyWith(
            status: WatchlistStatus.ready,
            lists: _visibleLists,
            selectedId: exists ? selectedId : lists.firstOrNull?.id,
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(state.copyWith(status: WatchlistStatus.failure));
      },
    );
  }

  void select(int id) {
    _pendingSelection = null;
    emit(state.copyWith(selectedId: id));
  }

  Future<void> create(String name) => _save(() async {
    final previousSelection = state.selectedId;
    final id = await _repository.create(name);
    if (isClosed || state.selectedId != previousSelection) return;
    final alreadyLoaded = state.lists.any((list) => list.id == id);
    _pendingSelection = alreadyLoaded ? null : id;
    emit(state.copyWith(selectedId: id));
  }, 'Could not create the watchlist.');

  Future<void> rename(int id, String name) => _save(
    () => _repository.rename(id, name),
    'Could not rename the watchlist.',
  );

  Future<void> delete(int id) => _editStocks(
    id,
    () => _repository.delete(id),
    'Could not delete the watchlist.',
  );

  Future<void> addStocks(int id, Set<String> symbols) => _editStocks(
    id,
    () => _repository.addStocks(id, symbols),
    'Could not add the stocks.',
  );

  Future<bool> removeStock(int id, String symbol) async {
    final list = state.lists.where((list) => list.id == id).firstOrNull;
    if (list == null || !list.symbols.contains(symbol)) return false;

    return _editStocks(
      id,
      () => _repository.removeStock(id, symbol),
      'Could not remove $symbol.',
      optimisticSymbols: list.symbols.where((item) => item != symbol).toList(),
    );
  }

  Future<void> reorder(int id, int oldIndex, int newIndex) async {
    final list = state.selected;
    if (list == null ||
        list.id != id ||
        oldIndex == newIndex ||
        oldIndex < 0 ||
        newIndex < 0 ||
        oldIndex >= list.symbols.length ||
        newIndex >= list.symbols.length) {
      return;
    }

    final symbols = [...list.symbols];
    symbols.insert(newIndex, symbols.removeAt(oldIndex));
    await _editStocks(
      id,
      () => _repository.reorderStocks(list.id, symbols),
      'Could not reorder the stocks.',
      optimisticSymbols: symbols,
    );
  }

  Future<bool> _editStocks(
    int id,
    Future<void> Function() write,
    String failureMessage, {
    List<String>? optimisticSymbols,
  }) async {
    if (_stockWrites.containsKey(id)) {
      _showSaveError('Wait for the current watchlist change to finish.');
      return false;
    }

    _stockWrites[id] = optimisticSymbols;
    if (optimisticSymbols != null) emit(state.copyWith(lists: _visibleLists));
    final saved = await _save(write, failureMessage);
    _stockWrites.remove(id);
    if (isClosed || optimisticSymbols == null) return saved;

    // Keep the saved order while Drift fetches the next snapshot. On failure,
    // reveal the latest stored stocks without undoing edits to other lists.
    if (saved) {
      _storedLists = [
        for (final list in _storedLists)
          list.id == id ? list.copyWith(symbols: optimisticSymbols) : list,
      ];
    }
    emit(state.copyWith(lists: _visibleLists));
    return saved;
  }

  Future<bool> _save(
    Future<void> Function() write,
    String failureMessage,
  ) async {
    try {
      await write();
      return true;
    } catch (error, stackTrace) {
      if (isClosed) return false;
      addError(error, stackTrace);
      _showSaveError(failureMessage);
      return false;
    }
  }

  void _showSaveError(String message) {
    if (state.saveError == message) emit(state.copyWith(saveError: null));
    emit(state.copyWith(saveError: message));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
