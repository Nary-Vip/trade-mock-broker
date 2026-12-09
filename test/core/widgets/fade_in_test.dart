import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/theme/app_motion.dart';
import 'package:trading_app/core/widgets/empty_state.dart';
import 'package:trading_app/core/widgets/fade_in.dart';
import 'package:trading_app/features/trading/domain/order.dart';
import 'package:trading_app/features/trading/presentation/confirmation_page.dart';

void main() {
  double opacity(WidgetTester tester) => tester
      .widget<Opacity>(
        find.descendant(
          of: find.byType(FadeIn),
          matching: find.byType(Opacity),
        ),
      )
      .opacity;

  testWidgets('empty state fades in and respects reduced motion', (
    tester,
  ) async {
    const app = MaterialApp(
      home: Scaffold(
        body: EmptyState(icon: Icons.inbox, message: 'No holdings'),
      ),
    );
    await tester.pumpWidget(app);
    expect(opacity(tester), 0);
    await tester.pump(AppDurations.medium ~/ 2);
    expect(opacity(tester), inExclusiveRange(0, 1));

    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pump();
    expect(opacity(tester), 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app);
    expect(opacity(tester), 1);
  });

  testWidgets('receipt details fade in after the check animation', (
    tester,
  ) async {
    final order = Order(
      id: 1,
      symbol: 'TCS',
      side: OrderSide.buy,
      quantity: 1,
      price: const Money(100005),
      value: const Money(100005),
      createdAt: DateTime.utc(2026, 12, 9),
    );
    await tester.pumpWidget(MaterialApp(home: ConfirmationPage(order: order)));
    expect(opacity(tester), 0);
    await tester.pump(AppDurations.medium);
    expect(opacity(tester), 0);
    await tester.pump(AppDurations.medium ~/ 2);
    expect(opacity(tester), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
  });
}
