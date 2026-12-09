import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/router.dart';

void main() {
  testWidgets('opens dark and keeps a tab branch mounted across switches', (
    tester,
  ) async {
    final router = createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(TradingApp(router: router));
    await tester.pumpAndSettle();

    final watchlists = find.text('Your watchlists will appear here.');
    final watchlistsElement = tester.element(watchlists);
    expect(Theme.of(watchlistsElement).brightness, Brightness.dark);

    await tester.tap(find.text('Market'));
    await tester.pumpAndSettle();
    expect(find.text('Live prices will appear here.'), findsOneWidget);

    await tester.tap(find.text('Holdings'));
    await tester.pumpAndSettle();
    expect(find.text('Your holdings will appear here.'), findsOneWidget);

    await tester.tap(find.text('Watchlists'));
    await tester.pumpAndSettle();
    expect(tester.element(watchlists), same(watchlistsElement));
  });
}
