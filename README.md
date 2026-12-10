# Trade

Trade is a Flutter assignment app for simulated stock trading. It follows ten stocks on a shared mock price feed, starts with a **₹10,00,000** simulated wallet, and stores watchlists, wallet balances, filled orders, and holdings on the device. The app runs offline without accounts, API keys, or a backend.

**[Watch the walkthrough video](https://drive.google.com/file/d/1iDBzfA7DXXqkhcQBSlKeSyq8enjwjomC/view?usp=sharing)** · **[Download the Android APK](https://github.com/Nary-Vip/trade-mock-broker/releases/download/v1.0.0/trade-v1.0.0.apk)**

| Feature | What to review |
| --- | --- |
| **Watchlists** | Create, rename, or delete lists. Use **+** to add stocks, drag to reorder, and swipe left to remove. Tap a stock to open its order ticket. |
| **Live market** | See last traded price, change, change percentage, and a green or red tick indicator. Open **Tick rate** to change the feed speed and see the measured update rate. |
| **Buy/Sell ticket** | Enter a whole-share quantity, see the live order estimate, and place a simulated market order. The ticket checks cash or available shares and shows the executed price and total on the receipt. |
| **Holdings** | See quantity, average cost, live value, and P&L for each holding and the portfolio. Sort by P&L, symbol, or current value. |

## Run locally

Use Flutter stable and start an Android emulator or connect an Android device. The verified setup used **Flutter 3.50.0 and Dart 3.14.0**. Run these commands from the repository root.

```sh
flutter pub get
flutter run
```

The repository includes the generated Drift and Freezed sources. The Android application ID is `com.naryvip.trading_app` and the iOS bundle ID is `com.naryvip.tradingApp`.

**Platform verification.** I built this project on a Windows laptop, then manually tested the app and profiled performance on two physical Android phones, a mid-range **Poco F5** and a budget **Samsung F07**. iOS build and launch testing were unavailable on Windows and remain pending on a Mac with Xcode. The iOS target includes the app icon and launch screen.

**Build setup.** The project uses Flutter’s default build setup. Product flavors were outside the assignment scope.

## Stack and implementation

| Area | Tools and packages |
| --- | --- |
| UI | Flutter, Dart, `material_ui`, and bundled Inter fonts. Shared theme tokens keep colors, typography, and motion consistent. |
| State and routing | `flutter_bloc`, `bloc_concurrency`, `freezed_annotation`, and `go_router`. Screen-scoped BLoCs and Cubits own state, with typed Freezed models and repository streams. |
| Local data | Drift, `drift_flutter`, SQLite, and `path_provider`. Drift supplies reactive queries and transactions, and `path_provider` locates the app’s storage directory. |
| Formatting and tooling | `intl` handles Indian digit grouping. `build_runner` runs the `freezed` and `drift_dev` generators, and `flutter_lints` supplies analysis rules. |
| Tests | `flutter_test`, `bloc_test`, `mocktail`, and `fake_async` cover widgets, state transitions, collaborators, and deterministic timing. |

- **Live data.** One timer drives the simulated feed and publishes the stocks in turn. Each stock has one quote notifier shared by all screens. Visible rows subscribe by symbol, hidden tabs stop quote-driven rebuilding, and the portfolio summary reads the same feed. Stable row keys preserve stock bindings through reorders. Holdings re-sort on a short throttle when ranks change.
- **Order execution.** The ticket captures the current price at submission. A single database transaction revalidates cash or shares held and updates the wallet, holding, and order record together.
- **Money and persistence.** Amounts use integer paise. Holdings store remaining cost basis and calculate the displayed average separately. On cold launch, saved account data is restored and the mock feed starts from its seed prices, so live valuation and P&L can change.

For code review, `lib/app` contains startup and routing, `lib/core` contains the feed, money, database schema, and shared UI, and `lib/features` contains the feature implementations. [Source tree](lib/) · [Package manifest](pubspec.yaml)

## Performance

Profiled in `--profile` mode on a Poco F5 and a Samsung F07 at the 10-tick preset (100 quote updates per second), with the Market, Watchlists, and Holdings tabs idle and scrolling. Profiling found three sources of jank.

| Cause | Fix |
| --- | --- |
| Every timer callback updated all ten stocks at once, so one frame re-laid out about 20 price lines. | The feed publishes one stock per time slot, round-robin. Each stock still gets the selected rate, and a late callback catches up in one update per stock. |
| The runtime tabular-figures font feature made each live price expensive to lay out. | Tabular digits are baked into the bundled Inter files with `tool/bake_tabular_figures.py`, so no font feature runs at runtime. |
| The tick indicator repainted its whole row on every animation frame, so the Market and Watchlists rows were redrawn on almost every frame. | The indicator fades with `FadeTransition`, which updates only its layer's opacity. |

UI-thread time per frame at 120 Hz, against an 8.33 ms budget:

| Screen at 10 ticks/sec | Before p99 | After p99 | Frames over budget, after |
| --- | --- | --- | --- |
| Market, idle | 9.3 ms | 3.0–4.0 ms | 0 |
| Market, scrolling | 8.8 ms | 3.8 ms | 0 |
| Holdings | 9–10 ms on every tick | 4.4 ms | 0 |

Dropped frames, counted by SurfaceFlinger after the fixes:

| Screen at 10 ticks/sec | Poco F5 at 60 Hz | Samsung F07 at 90 Hz |
| --- | --- | --- |
| Market, idle and scrolling | 0 of 383 | 0 of 588 |
| Watchlists, idle and scrolling | 1 of 396 | 0 of 915 |
| Holdings | 0 | 0 of 482 |

## Tests and coverage

**50 automated tests passed**, including **16 widget tests**. Static analysis reported zero issues. Line coverage was **95.15%** across instrumented handwritten Dart sources in `lib/` (1,256 of 1,320 lines, with generated Drift and Freezed files excluded).

| Test area | Examples |
| --- | --- |
| Unit and timing | Exact money parsing, cost-basis and P&L rounding, feed rates, delayed ticks, and pause behavior. |
| Repositories and SQLite | Watchlist and account persistence after reopening, submit-time price capture, balance and share checks, and order rollback. |
| BLoC and Cubit | Quantity validation, duplicate-submit prevention, watchlist selection and failed-edit recovery, and live holdings sort. |
| Widgets | Quote rebuild isolation, hidden-tab refresh, watchlist gestures, ticket eligibility, reduced motion, receipt transitions, and startup retry. |

```sh
flutter analyze
flutter test
flutter test --coverage
```

The coverage command writes a line coverage report to `coverage/lcov.info`.

Regenerate the Drift and Freezed sources after changing tables or models.

```sh
dart run build_runner build
```

## Reviewer walkthrough

1. Create two watchlists, add the same stock to both, and confirm its price matches. Reorder and remove a stock.
2. Open **Market → Tick rate** and select **10**. Ten symbols at that setting target **100 quote updates per second**; the meter shows the actual delivery rate.
3. Open a stock’s ticket, try an invalid quantity or unaffordable buy, then submit a valid buy and inspect the receipt.
4. Open Holdings, switch sort modes, and partially sell a position. Restart the app and check the saved watchlists, quantity, average cost, and invested amount.

To review frame timing, run `flutter run --profile` on a physical Android device and inspect UI and raster frames in DevTools while scrolling at the 10-tick preset.
