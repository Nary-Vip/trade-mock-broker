# Trade

A Flutter app for simulated stock trading on Android and iOS. Prices come from an in-app feed, and watchlists, wallet balances, holdings, and filled orders are stored locally. The app starts with a simulated wallet of **₹10,00,000**.

## Run locally

Use Flutter stable with Dart 3.14 or later and a configured Android or iOS device. iOS development requires a Mac with Xcode. From the project root, run the following commands.

```sh
flutter pub get
flutter run
```

Generated Drift and Freezed sources are included. The app runs without credentials or a backend.

## Features

| Screen | What you can do |
|---|---|
| Watchlists | Create, rename, and delete lists. Add stocks with **+**, reorder with the drag handles, and swipe left to remove a stock. |
| Market | Follow all ten stocks, their last traded prices, and their changes from the simulated previous close. The dot beside each price shows the direction of the latest tick. |
| Order ticket | Open a stock from Watchlists or Holdings. Buy or sell whole shares, see the live estimate, and review the filled price and total on the receipt. |
| Holdings | See quantity, average cost, live position value, and P&L. Sort by P&L, symbol, or current value. |

## How it works

```text
lib/
  app/       Startup, repository providers, and routing
  core/      Market feed, money, SQLite schema, theme, and shared widgets
  features/  Market, watchlists, order ticket, and holdings
test/
  core/      Money, database, tick timing, and live quote widgets
  features/  Repository, BLoC, and screen tests
```

- **Market data.** One timer drives a bounded random walk for all ten symbols in ₹0.05 increments. Each symbol has one shared quote notifier. If a timer callback is delayed, the feed advances simulated time and publishes the latest quote for each symbol. The Market rate meter counts updates actually delivered.
- **Orders and money.** The ticket estimates at the current quote. Submission captures a fixed price before the database transaction, then validates the balance or shares held and saves the wallet, position, and order together. All money uses integer paise. Holdings keep remaining cost basis, and average cost is rounded only for display.
- **Rendering.** Screen-scoped BLoCs or Cubits manage form and list state. Live rows subscribe to their own symbols, and holdings re-sort on a short throttle when ranks change. The summary and rows read the same feed. The quote feed pauses when the app backgrounds.

The price feed restarts from its seed prices on a cold launch. Saved holdings and watchlists are restored, so their live values can change after a restart.

## Verification

```sh
flutter analyze
flutter test
flutter test --coverage
```

Regenerate Dart sources after changing Drift tables or Freezed models.

```sh
dart run build_runner build
```

For a performance check, run `flutter run --profile` on a physical device. In **Market → Tick rate**, choose **10** per stock. With the app in the foreground, the meter should show roughly 100 delivered updates per second. Check the UI and raster frame timings in DevTools while scrolling Market and Holdings with all ten stocks held.

## Walkthrough

1. Create a watchlist, add several stocks, reorder two rows, and remove one. Add a shared stock to a second list.
2. Open Market and switch to the **10** tick-rate preset. Show the rate meter, directional dots, and live changes.
3. Open a ticket from a watchlist, show an invalid quantity or an unaffordable buy, then place a valid buy and show the receipt.
4. Open Holdings, switch sort modes, and partially sell a position. Restart the app and show the restored watchlists, quantity, and average cost.
