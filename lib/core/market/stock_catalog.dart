import '../money/money.dart';
import 'stock.dart';

abstract final class StockCatalog {
  static const exchange = 'NSE';

  static bool contains(String symbol) =>
      all.any((stock) => stock.symbol == symbol);

  static const all = [
    Stock(
      symbol: 'RELIANCE',
      startingPrice: Money(295000),
      volatilityTicks: 16,
    ),
    Stock(symbol: 'TCS', startingPrice: Money(410000), volatilityTicks: 20),
    Stock(symbol: 'INFY', startingPrice: Money(185000), volatilityTicks: 14),
    Stock(
      symbol: 'HDFCBANK',
      startingPrice: Money(170000),
      volatilityTicks: 10,
    ),
    Stock(
      symbol: 'ICICIBANK',
      startingPrice: Money(125000),
      volatilityTicks: 10,
    ),
    Stock(symbol: 'SBIN', startingPrice: Money(82000), volatilityTicks: 8),
    Stock(symbol: 'ITC', startingPrice: Money(47000), volatilityTicks: 6),
    Stock(symbol: 'LT', startingPrice: Money(360000), volatilityTicks: 18),
    Stock(
      symbol: 'BHARTIARTL',
      startingPrice: Money(160000),
      volatilityTicks: 10,
    ),
    Stock(symbol: 'AXISBANK', startingPrice: Money(115000), volatilityTicks: 8),
  ];
}
