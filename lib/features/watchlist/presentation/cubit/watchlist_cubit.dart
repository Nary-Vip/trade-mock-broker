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
    @Default(false) bool saving,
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

  void load() {
    unawaited(_subscription?.cancel());
    emit(state.copyWith(status: WatchlistStatus.loading));
    _subscription = _repository.watchAll().listen(
      (lists) {
        final selectedId = _pendingSelection ?? state.selectedId;
        final exists = lists.any((list) => list.id == selectedId);
        if (exists) _pendingSelection = null;
        emit(
          state.copyWith(
            status: WatchlistStatus.ready,
            lists: lists,
            selectedId: exists ? selectedId : lists.firstOrNull?.id,
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        emit(state.copyWith(status: WatchlistStatus.failure));
      },
    );
  }

  void select(int id) {
    _pendingSelection = null;
    emit(state.copyWith(selectedId: id));
  }

  Future<void> create(String name) => _save(() async {
    final id = await _repository.create(name);
    if (isClosed) return;
    final alreadyLoaded = state.lists.any((list) => list.id == id);
    _pendingSelection = alreadyLoaded ? null : id;
    emit(state.copyWith(selectedId: id));
  }, 'Could not create the watchlist.');

  Future<void> rename(int id, String name) => _save(
    () => _repository.rename(id, name),
    'Could not rename the watchlist.',
  );

  Future<void> delete(int id) =>
      _save(() => _repository.delete(id), 'Could not delete the watchlist.');

  Future<void> addStocks(int id, Set<String> symbols) => _save(
    () => _repository.addStocks(id, symbols),
    'Could not add the stocks.',
  );

  Future<void> removeStock(int id, String symbol) => _save(
    () => _repository.removeStock(id, symbol),
    'Could not remove $symbol.',
  );

  Future<void> reorder(int id, int oldIndex, int newIndex) async {
    final list = state.selected;
    if (list == null ||
        list.id != id ||
        state.saving ||
        oldIndex == newIndex ||
        oldIndex < 0 ||
        newIndex < 0 ||
        oldIndex >= list.symbols.length ||
        newIndex >= list.symbols.length) {
      return;
    }

    final symbols = [...list.symbols];
    symbols.insert(newIndex, symbols.removeAt(oldIndex));
    final reordered = list.copyWith(symbols: symbols);
    await _save(
      () => _repository.reorderStocks(list.id, symbols),
      'Could not reorder the stocks.',
      optimistic: state.copyWith(
        lists: [
          for (final entry in state.lists)
            entry.id == list.id ? reordered : entry,
        ],
      ),
    );
  }

  Future<void> _save(
    Future<void> Function() write,
    String failureMessage, {
    WatchlistState? optimistic,
  }) async {
    if (state.saving) return;
    final previousLists = state.lists;
    emit((optimistic ?? state).copyWith(saving: true, saveError: null));
    try {
      await write();
      if (!isClosed) emit(state.copyWith(saving: false));
    } catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(
        state.copyWith(
          saving: false,
          saveError: failureMessage,
          lists: optimistic == null ? state.lists : previousLists,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
