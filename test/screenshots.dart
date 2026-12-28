// Снимки экранов на тестовых ответах: flutter test --update-goldens test/screenshots.dart
import 'package:flowly_admin/main.dart';
import 'package:flowly_admin/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake.dart';

void main() {
  testWidgets('screenshots', (tester) async {
    await loadAppFont();
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(832, 1848);
    tester.view.padding = const FakeViewPadding(top: 88);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(FlowLyAdminApp(store: fakeStore()));

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      // SVG-иконки грузятся асинхронно.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../docs/screenshots/$name.png'));
    }

    const names = ['overview', 'users', 'servers', 'events', 'finance'];
    for (var i = 0; i < names.length; i++) {
      await tester.tap(find.byKey(Key('tab$i')));
      await shot(names[i]);
    }
    await tester.tap(find.byKey(const Key('tab2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('keepAliveEntry')));
    await shot('keep_alive');
  });
}
