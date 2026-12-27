import 'package:flowly_admin/data.dart';
import 'package:flowly_admin/main.dart';
import 'package:flowly_admin/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFont();
  });

  Future<void> start(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlowLyAdminApp());
    await tester.pumpAndSettle();
  }

  Future<void> tab(WidgetTester tester, int i) async {
    await tester.tap(find.byKey(Key('tab$i')));
    await tester.pumpAndSettle();
  }

  Future<void> scrollToEnd(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, -2000));
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(416, 924), Size(360, 640)]) {
    testWidgets('все экраны без переполнений, $size', (tester) async {
      await start(tester, size);
      for (var i = 0; i < 5; i++) {
        await tab(tester, i);
        await scrollToEnd(tester);
        expect(tester.takeException(), isNull, reason: 'вкладка $i');
      }
      await tab(tester, 2);
      await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, 2000));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('keepAliveEntry')));
      await tester.pumpAndSettle();
      expect(find.text('Render Keep Alive'), findsOneWidget);
      await scrollToEnd(tester);
      expect(tester.takeException(), isNull, reason: 'Keep Alive');
    });
  }

  testWidgets('поиск по аккаунтам', (tester) async {
    await start(tester, const Size(416, 924));
    await tab(tester, 1);
    await tester.scrollUntilVisible(find.byType(TextField), 200, scrollable: find.byType(Scrollable).hitTestable().first);
    await tester.enterText(find.byType(TextField), '0178');
    await tester.pumpAndSettle();
    expect(find.text('demo_0178'), findsOneWidget);
    expect(find.text('demo_0421'), findsNothing);
  });

  test('Keep Alive пишет проверку по истечении интервала', () {
    final model = KeepAliveModel();
    final before = model.checks.length;
    for (var i = 0; i < 300; i++) {
      model.tick();
    }
    expect(model.checks.length, before + 1);
    expect(model.remaining, 600);
    expect(clock(model.checks.first.at), '00:12:48');
  });

  test('суммы в отчёте сходятся с макетом', () {
    expect(expenses.fold(0, (s, e) => s + e.$2), 120);
    expect(donationsByWeek.fold(0, (s, v) => s + v), 86);
    expect(financeCsv(), contains('Расходы,База данных,40'));
  });
}
