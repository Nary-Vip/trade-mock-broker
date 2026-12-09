import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/market/market_feed.dart';
import '../../domain/holding.dart';
import '../cubit/holdings_cubit.dart';
import 'holding_row.dart';

class HoldingsList extends StatelessWidget {
  const HoldingsList({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketFeed>();
    return BlocSelector<
      HoldingsCubit,
      HoldingsState,
      (Map<String, Holding>, List<String>)
    >(
      selector: (state) => (state.positions, state.orderedSymbols),
      builder: (context, portfolio) {
        final (positions, symbols) = portfolio;
        final indices = {
          for (final (index, symbol) in symbols.indexed) symbol: index,
        };

        return ListView.builder(
          key: const PageStorageKey('holdings-rows'),
          itemCount: symbols.length,
          findChildIndexCallback: (key) => switch (key) {
            ValueKey<String>(:final value) => indices[value],
            _ => null,
          },
          itemBuilder: (context, index) {
            final symbol = symbols[index];
            return HoldingRow(
              key: ValueKey(symbol),
              holding: positions[symbol]!,
              quote: feed.quoteOf(symbol),
              onTap: () => context.push(AppRoutes.buyTicket(symbol)),
            );
          },
        );
      },
    );
  }
}
