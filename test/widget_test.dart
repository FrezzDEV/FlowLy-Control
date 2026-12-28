import 'package:flowly_admin/api.dart';
import 'package:flowly_admin/main.dart';
import 'package:flowly_admin/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFont();
  });
  setUp(requested.clear);

  test('цифры берутся из Render и сервера', () async {
    final store = fakeStore();
    await store.init();
    expect(store.stats!['accounts'], 42);
    expect(store.service!.name, 'flowly-api');
    expect(store.serverErrors, 1);
    expect(store.pings.single.ok, isTrue);
    expect(store.incidents.map((i) => i.title), contains('503 GET /api/v1/track/:id/stream'));
    store.dispose();
  });

  test('поисковые фразы из журнала не сохраняются', () {
    final r = RequestLog.parse({'message': 'x "GET /api/v1/search?q=secret HTTP/1.1" 200 OK'})!;
    expect(r.path, '/api/v1/search');
  });

  test('токен администратора не уходит в Render и на /health', () async {
    final store = fakeStore();
    await store.init();
    for (final r in requested) {
      final auth = r.headers['Authorization'];
      if (r.url.host == 'api.render.com') expect(auth, 'Bearer rnd_test');
      if (r.url.path == '/health') expect(auth, isNull);
      if (r.url.path.startsWith('/api/v2/admin')) expect(auth, 'Bearer secret-token');
    }
    store.dispose();
  });

  test('без админ-эндпоинтов нет выдуманных цифр', () async {
    final store = fakeStore(adminStatus: 404);
    await store.init();
    expect(store.stats, isNull);
    expect(store.adminError, 'На этом сервере ещё нет админ-эндпоинтов');
    store.dispose();
  });

  test('по http токен не отправляется', () async {
    final store = fakeStore(vault: {'admin_token': 't', 'server_url': 'http://flowly.example'});
    await store.init();
    expect(requested.where((r) => r.url.path.startsWith('/api/')), isEmpty);
    expect(store.adminError, contains('https'));
    store.dispose();
  });

  for (final size in const [Size(416, 924), Size(360, 640)]) {
    for (final vault in [connected, <String, String>{}]) {
      testWidgets('все экраны без переполнений, $size, ключей: ${vault.length}', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(FlowLyAdminApp(store: fakeStore(vault: vault)));
        await tester.pumpAndSettle();
        Future<void> scroll() async {
          await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, -3000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        for (var i = 0; i < 5; i++) {
          await tester.tap(find.byKey(Key('tab$i')));
          await tester.pumpAndSettle();
          await scroll();
        }
        await tester.tap(find.byKey(const Key('tab2')));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView).hitTestable().first, const Offset(0, 3000));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('keepAliveEntry')));
        await tester.pumpAndSettle();
        expect(find.text('Render Keep Alive'), findsOneWidget);
        await scroll();
      });
    }
  }
}
