import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:devo_app/core/theme.dart';
import 'package:devo_app/screens/daily_pooja/daily_pooja_screen.dart';
import 'package:devo_app/screens/home/home_screen.dart';
import 'package:devo_app/screens/isha/isha_screen.dart';
import 'package:devo_app/screens/reader/reader_screen.dart';
import 'package:devo_app/screens/settings/settings_screen.dart';

void main() {
  Future<void> pumpAtSize(
    WidgetTester tester,
    Widget screen,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: const TextScaler.linear(1.3),
            ),
            child: screen,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  for (final size in [const Size(393, 852), const Size(360, 640)]) {
    testWidgets('No overflow on HomeScreen at $size (130% text)', (t) async {
      await pumpAtSize(t, const HomeScreen(), size);
      expect(t.takeException(), isNull);
    });

    testWidgets('No overflow on DailyPoojaScreen at $size (130% text)',
        (t) async {
      await pumpAtSize(t, const DailyPoojaScreen(), size);
      expect(t.takeException(), isNull);
    });

    testWidgets('No overflow on ReaderScreen at $size (130% text)', (t) async {
      await pumpAtSize(
        t,
        const ReaderScreen(categoryId: 'ayyappa', chantId: 'ayyappa-108'),
        size,
      );
      expect(t.takeException(), isNull);
    });

    testWidgets('No overflow on IshaScreen at $size (130% text)', (t) async {
      await pumpAtSize(t, const IshaScreen(), size);
      expect(t.takeException(), isNull);
    });

    testWidgets('No overflow on SettingsScreen at $size (130% text)',
        (t) async {
      await pumpAtSize(t, const SettingsScreen(), size);
      expect(t.takeException(), isNull);
    });
  }
}
