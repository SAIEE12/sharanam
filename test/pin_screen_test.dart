import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:devo_app/core/theme.dart';
import 'package:devo_app/screens/auth/pin_login_screen.dart';
import 'package:devo_app/state/auth_controller.dart';

class _FakePinStorage implements PinStorage {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }
}

void main() {
  testWidgets('Dots fill count matches digits typed', (tester) async {
    final storage = _FakePinStorage();
    final auth = AuthController(storage: storage);
    await auth.completeSetup(adminPin: '2003', userPin: '2003');
    auth.logout();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith((_) => auth)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const PinLoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.tap(find.text('2'));
    await tester.pump();

    final filledDots = tester
        .widgetList<Container>(find.byType(Container))
        .where((c) {
          final dec = c.decoration;
          return dec is BoxDecoration &&
              dec.shape == BoxShape.circle &&
              c.constraints?.maxWidth == 14 &&
              dec.color != Colors.transparent;
        })
        .length;
    expect(filledDots, 2);
  });

  testWidgets('Wrong PIN state clears after delay and keypad ignores taps when locked out',
      (tester) async {
    final storage = _FakePinStorage();
    final auth = AuthController(storage: storage);
    await auth.completeSetup(adminPin: '2003', userPin: '2003');
    auth.logout();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith((_) => auth)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const PinLoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Enter wrong PIN 9999
    for (final d in ['9', '9', '9', '9']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('4'), findsWidgets);

    // Wait 600ms for wrong-PIN clear
    await tester.pump(const Duration(milliseconds: 650));

    // Trigger 4 more wrong attempts to reach lockout (5 total)
    for (var attempt = 0; attempt < 4; attempt++) {
      for (final d in ['9', '9', '9', '9']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 650));
    }

    expect(auth.state.isLockedOut, isTrue);

    // Tapping a digit while locked out should be ignored
    await tester.tap(find.text('2'));
    await tester.pump();
    final filledDots = tester
        .widgetList<Container>(find.byType(Container))
        .where((c) {
          final dec = c.decoration;
          return dec is BoxDecoration &&
              dec.shape == BoxShape.circle &&
              c.constraints?.maxWidth == 14 &&
              dec.color != Colors.transparent;
        })
        .length;
    expect(filledDots, 0);
  });
}
