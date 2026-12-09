import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/market/market_feed.dart';
import '../../data/holdings_repository.dart';
import '../../domain/holding.dart';
import '../../domain/holdings_sort.dart';

part 'holdings_cubit.freezed.dart';

enum HoldingsStatus { loading, ready, failure }

@freezed
abstract class HoldingsState with _$HoldingsState {
  const factory HoldingsState({
    @Default(HoldingsStatus.loading) HoldingsStatus status,
    @Default(HoldingsSort.profitLoss) HoldingsSort sort,
    @Default(<String, Holding>{}) Map<String, Holding> positions,
    @Default(<String>[]) List<String> orderedSymbols,
  }) = _HoldingsState;
}

class HoldingsCubit extends Cubit<HoldingsState> {
  HoldingsCubit(this._repository, this._feed) : super(const HoldingsState());

  static const _resortInterval = Duration(milliseconds: 300);

  final HoldingsRepository _repository;
  final MarketFeed _feed;
  StreamSubscription<List<Holding>>? _holdingsSubscription;
  StreamSubscription<void>? _tickSubscription;
  Timer? _resortTimer;
  bool _visible = false;

  void load() {
    _cancelSort();
    unawaited(_holdingsSubscription?.cancel());
    _tickSubscription ??= _feed.ticks.listen((_) => _scheduleSort());
    emit(state.copyWith(status: HoldingsStatus.loading));
    _holdingsSubscription = _repository.watch().listen(
      (holdings) {
        final positions = {
          for (final holding in holdings) holding.symbol: holding,
        };
        emit(
          state.copyWith(
            status: HoldingsStatus.ready,
            positions: positions,
            orderedSymbols: _ordered(positions, state.sort),
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(state.copyWith(status: HoldingsStatus.failure));
      },
    );
  }

  void setVisible(bool visible) {
    if (_visible == visible) return;
    _visible = visible;
    if (visible) {
      _refreshOrder();
    } else {
      _cancelSort();
    }
  }

  void setSort(HoldingsSort sort) {
    if (sort == state.sort) return;
    _cancelSort();
    emit(
      state.copyWith(
        sort: sort,
        orderedSymbols: _ordered(state.positions, sort),
      ),
    );
  }

  void _scheduleSort() {
    if (!_visible ||
        state.status != HoldingsStatus.ready ||
        state.sort == HoldingsSort.symbol ||
        state.positions.length < 2 ||
        _resortTimer != null) {
      return;
    }
    _resortTimer = Timer(_resortInterval, () {
      _resortTimer = null;
      _refreshOrder();
    });
  }

  void _refreshOrder() {
    if (state.status != HoldingsStatus.ready ||
        state.sort == HoldingsSort.symbol) {
      return;
    }
    final latest = _ordered(state.positions, state.sort);
    final changed = latest.indexed.any(
      (entry) => entry.$2 != state.orderedSymbols[entry.$1],
    );
    if (changed) emit(state.copyWith(orderedSymbols: latest));
  }

  List<String> _ordered(Map<String, Holding> positions, HoldingsSort sort) {
    final symbols = positions.keys.toList();
    if (sort == HoldingsSort.symbol || symbols.length < 2) {
      return symbols..sort();
    }

    final scores = {
      for (final holding in positions.values)
        holding.symbol:
            holding.valueAt(_feed.snapshot(holding.symbol).ltp).paise -
            (sort == HoldingsSort.profitLoss ? holding.costBasis.paise : 0),
    };
    return symbols..sort((first, second) {
      final rank = scores[second]!.compareTo(scores[first]!);
      return rank != 0 ? rank : first.compareTo(second);
    });
  }

  void _cancelSort() {
    _resortTimer?.cancel();
    _resortTimer = null;
  }

  @override
  Future<void> close() async {
    _cancelSort();
    await _tickSubscription?.cancel();
    await _holdingsSubscription?.cancel();
    await super.close();
  }
}
