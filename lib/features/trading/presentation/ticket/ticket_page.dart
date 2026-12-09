import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../data/trading_repository.dart';
import '../../domain/order.dart';
import 'ticket_bloc.dart';
import 'widgets/ticket_footer.dart';
import 'widgets/ticket_form_fields.dart';
import 'widgets/ticket_order_details.dart';

class TicketPage extends StatelessWidget {
  const TicketPage({
    required this.symbol,
    required this.initialSide,
    super.key,
  });

  final String symbol;
  final OrderSide initialSide;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => TicketBloc(
      context.read<TradingRepository>(),
      symbol,
      initialSide: initialSide,
    )..add(const TicketOpened()),
    child: TicketView(symbol: symbol),
  );
}

class TicketView extends StatelessWidget {
  const TicketView({required this.symbol, super.key});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final quote = context.read<MarketFeed>().quoteOf(symbol);
    final submitting = context.select(
      (TicketBloc bloc) => bloc.state.status == TicketStatus.submitting,
    );
    return BlocListener<TicketBloc, TicketState>(
      listenWhen: (previous, current) =>
          previous.order != current.order && current.order != null,
      listener: (context, state) =>
          context.pushReplacement(AppRoutes.confirmation, extra: state.order),
      child: PopScope(
        canPop: !submitting,
        child: Scaffold(
          appBar: AppBar(title: const SectionHeader('Order ticket')),
          body: BlocSelector<TicketBloc, TicketState, (bool, String?)>(
            selector: (state) => (state.account != null, state.accountError),
            builder: (context, view) {
              final (loaded, error) = view;
              if (error != null) {
                return EmptyState(
                  icon: Icons.error_outline,
                  message: error,
                  action: AppButton(
                    label: 'Try again',
                    onPressed: () =>
                        context.read<TicketBloc>().add(const TicketOpened()),
                  ),
                );
              }
              if (!loaded) {
                return const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Loading order ticket',
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  SectionHeader(symbol),
                  const SizedBox(height: AppSpacing.large),
                  const TicketSideToggle(),
                  const SizedBox(height: AppSpacing.page),
                  const TicketQuantityField(),
                  const SizedBox(height: AppSpacing.page),
                  TicketOrderDetails(quote: quote),
                ],
              );
            },
          ),
          bottomNavigationBar: TicketFooter(quote: quote),
        ),
      ),
    );
  }
}
