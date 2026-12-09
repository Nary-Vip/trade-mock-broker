import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trading_app/app/bootstrap.dart';
import 'package:trading_app/core/database/app_database.dart';

class _MockDatabase extends Mock implements AppDatabase {}

void main() {
  testWidgets('recovers from a startup database error without resetting data', (
    tester,
  ) async {
    final failed = _MockDatabase();
    final recovered = AppDatabase(NativeDatabase.memory());
    when(failed.initialize)
        .thenAnswer((_) async => throw StateError('Could not open database'));
    when(failed.close).thenAnswer((_) async {});
    await tester.runAsync(recovered.initialize);
    await tester.runAsync(
      () => recovered
          .update(recovered.watchlists)
          .write(
            WatchlistsCompanion.insert(
              name: 'Saved list',
              position: 0,
              createdAt: DateTime.utc(2026),
            ),
          ),
    );
    var attempts = 0;

    await tester.pumpWidget(
      AppBootstrap(openDatabase: () => attempts++ == 0 ? failed : recovered),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not open your trading data.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Saved list'), findsOneWidget);
    expect(attempts, 2);
    verify(failed.close).called(1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('disposing while retry closes the failed database once', (
    tester,
  ) async {
    final failed = _MockDatabase();
    final closing = Completer<void>();
    when(failed.initialize)
        .thenAnswer((_) async => throw StateError('Could not open database'));
    when(failed.close).thenAnswer((_) => closing.future);
    var attempts = 0;
    await tester.pumpWidget(
      AppBootstrap(
        openDatabase: () {
          attempts++;
          return failed;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    closing.complete();
    await tester.pumpAndSettle();

    expect(attempts, 1);
    verify(failed.close).called(1);
  });
}
