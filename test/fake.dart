// Выдуманные ответы серверов — только для тестов.
import 'dart:convert';

import 'package:flowly_admin/store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemoryVault implements Vault {
  MemoryVault([Map<String, String>? values]) : values = values ?? {};
  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

const connected = {'render_key': 'rnd_test', 'admin_token': 'secret-token'};

final requested = <http.BaseRequest>[];

AppStore fakeStore({Map<String, String> vault = connected, int adminStatus = 200}) => AppStore(
      vault: MemoryVault({...vault}),
      now: () => DateTime(2026, 12, 28, 12),
      client: MockClient((request) async {
        requested.add(request);
        http.Response json(Object body, [int status = 200]) =>
            http.Response.bytes(utf8.encode(jsonEncode(body)), status);
        final path = request.url.path;
        if (path == '/health') return json({'ok': true});
        if (path.startsWith('/api/v2/admin') && adminStatus != 200) return json({}, adminStatus);
        return switch (path) {
          '/v1/services' => json([
              {
                'service': {
                  'id': 'srv-1',
                  'name': 'flowly-api',
                  'ownerId': 'tea-1',
                  'suspended': 'not_suspended',
                  'serviceDetails': {'url': 'https://flowly.example', 'plan': 'free', 'region': 'frankfurt'},
                },
              }
            ]),
          '/v1/services/srv-1/deploys' => json([
              {
                'deploy': {
                  'status': 'live',
                  'createdAt': '2026-12-26T14:00:00Z',
                  'commit': {'message': 'Listening rooms\n\nbody'},
                },
              }
            ]),
          '/v1/postgres' => json([
              {
                'postgres': {'name': 'flowly-db', 'plan': 'free', 'status': 'available', 'expiresAt': '2027-01-18T00:00:00Z'},
              }
            ]),
          '/v1/logs' => json({
              'logs': [
                for (final line in [
                  '"GET /api/v1/search?q=secret+words HTTP/1.1" 200',
                  '"GET /api/v1/track/624696452/stream HTTP/1.1" 503',
                ])
                  {'message': 'INFO: 10.0.0.1:0 - $line', 'timestamp': '2026-12-28T09:00:00Z'},
              ],
            }),
          '/api/v2/admin/stats' => json({
              'accounts': 42, 'accounts_today': 3, 'verified': 21, 'guests': 70, 'online': 5,
              'active_today': 17, 'active_yesterday': 12, 'plays_today': 230, 'avg_listen_minutes': 24,
              'rooms_active': 1, 'reports_pending': 1,
              'days': [
                for (var i = 0; i < 30; i++)
                  {'date': '2026-12-${'${(i % 28) + 1}'.padLeft(2, '0')}', 'registrations': i % 4, 'active': 5 + i % 9},
              ],
              'reports': [
                {'title': 'Song', 'artist': 'Artist', 'reason': 'suspected_ai', 'status': 'pending'},
              ],
            }),
          '/api/v2/admin/accounts' => json({
              'data': [
                {'id': 1, 'username': 'alice', 'created_at': '2026-12-01T00:00:00Z', 'last_seen_at': null, 'online': true, 'verified': true},
                {'id': 2, 'username': 'bob', 'created_at': '2026-12-02T00:00:00Z', 'last_seen_at': null, 'online': false, 'verified': false},
              ],
            }),
          _ => json({}, 404),
        };
      }),
    );
