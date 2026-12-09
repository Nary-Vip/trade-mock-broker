import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/market/market_feed.dart';
import '../../../core/market/stock_catalog.dart';
import '../../../core/widgets/quote_row.dart';
import '../../../core/widgets/section_header.dart';
import 'tick_rate_sheet.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketFeed>();
    return Scaffold(
      appBar: AppBar(
        title: const SectionHeader('Market'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Tick rate',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              useRootNavigator: true,
              useSafeArea: true,
              showDragHandle: true,
              builder: (context) => TickRateSheet(feed: feed),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        key: const PageStorageKey('market-quotes'),
        itemCount: StockCatalog.all.length,
        addRepaintBoundaries: false,
        itemBuilder: (context, index) {
          final symbol = StockCatalog.all[index].symbol;
          return QuoteRow(
            key: ValueKey(symbol),
            symbol: symbol,
            quote: feed.quoteOf(symbol),
          );
        },
      ),
    );
  }
}
