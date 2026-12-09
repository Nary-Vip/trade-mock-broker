import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/trading/data/trading_repository.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/domain/order_failure.dart';
import 'package:trading_app/features/trading/presentation/ticket/ticket_bloc.dart';

class _MockTradingRepository extends Mock implements TradingRepository {}

const _account = (balance: Money(100000000), heldQuantity: 0);

void main() {
  late _MockTradingRepository repo;

  setUp(() {
    repo = _MockTradingRepository();
    when(() => repo.watchAccount('TCS'))
        .thenAnswer((_) => Stream.value(_account));
  });

  test(
    'validates exact typed or pasted text without stripping digits',
    () async {
      final bloc = TicketBloc(repo, 'TCS', initialSide: OrderSide.buy);
      addTearDown(bloc.close);
      const inputCases = [
        ('-2', null, 'Enter a whole number'),
        ('1.5', null, 'Enter a whole number'),
        (' 12 ', 12, null),
        ('0', null, 'Quantity must be at least 1'),
        ('1e3', null, 'Enter a whole number'),
        ('999999', 999999, null),
        ('1000000', null, 'Max quantity is 9,99,999'),
        ('1234567890123456789012', null, 'Max quantity is 9,99,999'),
        ('', null, 'Enter quantity'),
      ];
      for (final (input, quantity, error) in inputCases) {
        bloc.add(TicketQuantityChanged(input));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.quantity, quantity, reason: input);
        expect(bloc.state.quantityError, error, reason: input);
      }
    },
  );

  final order = Order(
    id: 1,
    symbol: 'TCS',
    side: OrderSide.buy,
    quantity: 2,
    price: const Money(100005),
    value: const Money(200010),
    createdAt: DateTime.utc(2026, 12, 8),
  );
  late Completer<Order> pending;

  blocTest<TicketBloc, TicketState>(
    'ignores duplicate submit events and locks edits while executing',
    setUp: () {
      pending = Completer<Order>();
      when(() => repo.placeMarketOrder('TCS', OrderSide.buy, 2))
          .thenAnswer((_) => pending.future);
    },
    build: () => TicketBloc(repo, 'TCS', initialSide: OrderSide.buy),
    act: (bloc) async {
      bloc.add(const TicketOpened());
      bloc.add(const TicketQuantityChanged('2'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketSubmitted());
      bloc.add(const TicketSubmitted());
      bloc.add(const TicketSideChanged(OrderSide.sell));
      bloc.add(const TicketQuantityChanged('9'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, TicketStatus.submitting);
      expect(bloc.state.side, OrderSide.buy);
      expect(bloc.state.quantity, 2);
      pending.complete(order);
    },
    verify: (bloc) {
      verify(() => repo.placeMarketOrder('TCS', OrderSide.buy, 2)).called(1);
      expect(bloc.state.status, TicketStatus.success);
      expect(bloc.state.order, order);
    },
  );

  blocTest<TicketBloc, TicketState>(
    'exposes a rejected sell inline and allows editing and retry',
    setUp: () {
      when(() => repo.placeMarketOrder('TCS', OrderSide.sell, 2))
          .thenThrow(const OrderFailure.insufficientShares(0));
    },
    build: () => TicketBloc(repo, 'TCS', initialSide: OrderSide.sell),
    act: (bloc) async {
      bloc.add(const TicketOpened());
      bloc.add(const TicketQuantityChanged('2'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TicketSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.status, TicketStatus.ready);
      expect(bloc.state.locked, isFalse);
      expect(bloc.state.submissionError, 'No holding to sell.');
    },
  );
}
