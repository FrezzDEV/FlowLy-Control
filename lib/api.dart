import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, [this.status]);
  final String message;
  final int? status;

  @override
  String toString() => message;
}

Future<dynamic> _getJson(http.Client client, Uri uri, String token, String who) async {
  final http.Response r;
  try {
    r = await client.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    }).timeout(const Duration(seconds: 70));
  } on TimeoutException {
    throw ApiException('$who не отвечает');
  } on http.ClientException {
    throw ApiException('$who: нет соединения');
  }
  if (r.statusCode != 200) {
    throw ApiException(
      switch (r.statusCode) {
        401 || 403 => '$who: ключ не принят',
        404 => '$who: не найдено',
        429 => '$who: слишком много запросов',
        503 => '$who: не настроен на сервере',
        _ => '$who: ошибка ${r.statusCode}',
      },
      r.statusCode,
    );
  }
  try {
    return jsonDecode(utf8.decode(r.bodyBytes));
  } on FormatException {
    throw ApiException('$who: непонятный ответ');
  }
}

DateTime? parseTime(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

class Service {
  Service(Map<String, dynamic> j)
      : id = j['id'] as String,
        name = j['name'] as String,
        ownerId = j['ownerId'] as String,
        suspended = j['suspended'] == 'suspended',
        url = (j['serviceDetails']?['url'] ?? '') as String,
        plan = (j['serviceDetails']?['plan'] ?? '—') as String,
        region = (j['serviceDetails']?['region'] ?? '—') as String;

  final String id, name, ownerId, url, plan, region;
  final bool suspended;
}

class Deploy {
  Deploy(Map<String, dynamic> j)
      : status = (j['status'] ?? '') as String,
        message = ((j['commit']?['message'] ?? 'Деплой') as String).split('\n').first,
        at = parseTime(j['finishedAt'] ?? j['createdAt']);

  final String status, message;
  final DateTime? at;

  bool get failed => status.endsWith('failed');
}

class Database {
  Database(Map<String, dynamic> j)
      : name = j['name'] as String,
        plan = (j['plan'] ?? '—') as String,
        status = (j['status'] ?? '—') as String,
        expiresAt = parseTime(j['expiresAt']);

  final String name, plan, status;
  final DateTime? expiresAt;
}

/// Один HTTP-запрос из журнала сервера. Параметры запроса отбрасываются:
/// в них бывают поисковые фразы пользователей.
class RequestLog {
  RequestLog(this.method, this.path, this.status, this.at);
  final String method, path;
  final int status;
  final DateTime? at;

  static final _line = RegExp(r'"([A-Z]+) ([^ ?"]+)[^ "]* HTTP/[\d.]+" (\d{3})');

  static RequestLog? parse(Map<String, dynamic> log) {
    final m = _line.firstMatch((log['message'] ?? '') as String);
    if (m == null) return null;
    final path = m[2]!
        .replaceAll(RegExp(r'/\d+(?=/|$)'), '/:id')
        .replaceAll(RegExp(r'(?<=/rooms/)[A-Z0-9]{6}(?=/|$)'), ':code');
    return RequestLog(m[1]!, path, int.parse(m[3]!), parseTime(log['timestamp']));
  }
}

class RenderApi {
  RenderApi(this.client, this.key);
  final http.Client client;
  final String key;

  Future<dynamic> _get(String path, Map<String, String> query) =>
      _getJson(client, Uri.https('api.render.com', '/v1/$path', query), key, 'Render');

  Future<List<Service>> services() async => [
        for (final e in await _get('services', {'limit': '100'}) as List)
          Service(e['service'] as Map<String, dynamic>),
      ];

  Future<List<Deploy>> deploys(String serviceId) async => [
        for (final e in await _get('services/$serviceId/deploys', {'limit': '10'}) as List)
          Deploy(e['deploy'] as Map<String, dynamic>),
      ];

  Future<List<Database>> databases() async => [
        for (final e in await _get('postgres', {'limit': '20'}) as List)
          Database(e['postgres'] as Map<String, dynamic>),
      ];

  Future<List<RequestLog>> requests(Service s) async {
    final j = await _get('logs', {'ownerId': s.ownerId, 'resource': s.id, 'limit': '100'});
    return [
      for (final e in (j['logs'] as List? ?? const []))
        if (RequestLog.parse(e as Map<String, dynamic>) case final r? when r.path != '/health') r,
    ];
  }
}

class Day {
  Day(Map<String, dynamic> j)
      : date = j['date'] as String,
        registrations = j['registrations'] as int,
        active = j['active'] as int;

  final String date;
  final int registrations, active;

  String get label => '${int.parse(date.substring(8))}.${date.substring(5, 7)}';
}

class Stats {
  Stats(this.j)
      : days = [for (final d in j['days'] as List) Day(d as Map<String, dynamic>)],
        reports = (j['reports'] as List).cast<Map<String, dynamic>>();

  final Map<String, dynamic> j;
  final List<Day> days;
  final List<Map<String, dynamic>> reports;

  int operator [](String key) => j[key] as int;
}

class Account {
  Account(Map<String, dynamic> j)
      : id = j['id'] as int,
        username = j['username'] as String,
        createdAt = parseTime(j['created_at']),
        lastSeenAt = parseTime(j['last_seen_at']),
        online = j['online'] as bool,
        verified = j['verified'] as bool;

  final int id;
  final String username;
  final DateTime? createdAt, lastSeenAt;
  final bool online, verified;

  bool get isNew => createdAt != null && DateTime.now().difference(createdAt!).inHours < 24;
}

/// Эндпоинты `/api/v2/admin/*` сервера FlowLy.
class AdminApi {
  AdminApi(this.client, this.base, this.token);
  final http.Client client;
  final Uri base;
  final String token;

  Future<dynamic> _get(String path, [Map<String, String>? query]) {
    // Токен администратора не должен уходить по открытому соединению.
    if (base.scheme != 'https') throw ApiException('Адрес сервера должен начинаться с https://');
    return _getJson(client, base.replace(path: '/api/v2/admin/$path', queryParameters: query), token, 'Сервер');
  }

  Future<Stats> stats() async => Stats(await _get('stats') as Map<String, dynamic>);

  Future<List<Account>> accounts() async => [
        for (final a in (await _get('accounts', {'limit': '200'}))['data'] as List)
          Account(a as Map<String, dynamic>),
      ];
}
