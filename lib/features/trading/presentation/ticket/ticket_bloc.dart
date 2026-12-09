import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/trading_repository.dart';
import '../../domain/order.dart';
import '../../domain/order_failure.dart';
import 'order_failure_message.dart';

part 'ticket_bloc.freezed.dart';

enum TicketStatus { loading, ready, submitting, success }

@freezed
sealed class TicketEvent with _$TicketEvent {
  const factory TicketEvent.opened() = TicketOpened;
  const factory TicketEvent.quantityChanged(String rawText) =
      TicketQuantityChanged;
  const factory TicketEvent.sideChanged(OrderSide side) = TicketSideChanged;
  const factory TicketEvent.submitted() = TicketSubmitted;
}

@freezed
abstract class TicketState with _$TicketState {
  const TicketState._();

  const factory TicketState({
    required OrderSide side,
    @Default(TicketStatus.loading) TicketStatus status,
    TicketAccount? account,
    @Default('') String quantityText,
    int? quantity,
    String? quantityError,
    String? accountError,
    String? submissionError,
    Order? order,
  }) = _TicketState;

  bool get locked =>
      status == TicketStatus.submitting || status == TicketStatus.success;
}

class TicketBloc extends Bloc<TicketEvent, TicketState> {
  TicketBloc(this._repository, this.symbol, {required OrderSide initialSide})
    : super(TicketState(side: initialSide)) {
    on<TicketOpened>(_onOpened, transformer: restartable());
    on<TicketQuantityChanged>(_onQuantityChanged);
    on<TicketSideChanged>(_onSideChanged);
    on<TicketSubmitted>(_onSubmitted, transformer: droppable());
  }

  static final _wholeQuantity = RegExp(r'^[1-9][0-9]*$');
  static final _maxQuantityDigits = maxOrderQty.toString().length;

  final TradingRepository _repository;
  final String symbol;

  Future<void> _onOpened(TicketOpened event, Emitter<TicketState> emit) async {
    emit(state.copyWith(accountError: null));
    await emit.forEach(
      _repository.watchAccount(symbol),
      onData: (account) => state.copyWith(
        account: account,
        accountError: null,
        status: state.status == TicketStatus.loading
            ? TicketStatus.ready
            : state.status,
      ),
      onError: (error, stackTrace) {
        addError(error, stackTrace);
        return state.copyWith(
          account: null,
          accountError: 'Could not load your balance or holdings.',
        );
      },
    );
  }

  void _onQuantityChanged(
    TicketQuantityChanged event,
    Emitter<TicketState> emit,
  ) {
    if (state.locked) return;
    final text = event.rawText.trim();
    final (quantity, error) = switch (text) {
      '' => (null, 'Enter quantity'),
      '0' => (null, 'Quantity must be at least 1'),
      _ when !_wholeQuantity.hasMatch(text) => (null, 'Enter a whole number'),
      _ when text.length > _maxQuantityDigits => (
        null,
        'Max quantity is 9,99,999',
      ),
      _ => (int.parse(text), null),
    };
    emit(
      state.copyWith(
        quantityText: event.rawText,
        quantity: quantity,
        quantityError: error,
        submissionError: null,
      ),
    );
  }

  void _onSideChanged(TicketSideChanged event, Emitter<TicketState> emit) {
    if (state.locked) return;
    emit(state.copyWith(side: event.side, submissionError: null));
  }

  Future<void> _onSubmitted(
    TicketSubmitted event,
    Emitter<TicketState> emit,
  ) async {
    final quantity = state.quantity;
    if (quantity == null || state.account == null || state.locked) return;

    final side = state.side;
    emit(
      state.copyWith(status: TicketStatus.submitting, submissionError: null),
    );
    try {
      final order = await _repository.placeMarketOrder(symbol, side, quantity);
      if (!emit.isDone) {
        emit(state.copyWith(status: TicketStatus.success, order: order));
      }
    } on OrderFailure catch (failure) {
      if (!emit.isDone) {
        emit(
          state.copyWith(
            status: TicketStatus.ready,
            submissionError: orderFailureMessage(failure),
          ),
        );
      }
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: TicketStatus.ready,
          submissionError: 'Could not place the order. Try again.',
        ),
      );
    }
  }
}
