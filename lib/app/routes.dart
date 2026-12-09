abstract final class AppRoutes {
  static const watchlist = '/watchlist';
  static const market = '/market';
  static const holdings = '/holdings';
  static const ticket = '/ticket';
  static const confirmation = '/confirmation';

  static String buyTicket(String symbol) => Uri(
    path: ticket,
    queryParameters: {'symbol': symbol, 'side': 'buy'},
  ).toString();
}
