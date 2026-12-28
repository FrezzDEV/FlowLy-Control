import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api.dart';

abstract class Vault {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class SecureVault implements Vault {
  static const _s = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _s.read(key: key);

  @override
  Future<void> write(String key, String value) => _s.write(key: key, value: value);
}

class Ping {
  Ping(this.at, this.status, this.ms);
  final DateTime at;

  /// `null` — сервер не ответил.
  final int? status;
  final int ms;

  bool get ok => status == 200;
}

class Incident {
  Incident(this.title, this.detail, this.at, {required this.high});
  final String title, detail;
  final DateTime? at;
  final bool high;
}

class AppStore extends ChangeNotifier {
  AppStore({http.Client? client, Vault? vault, DateTime Function()? now})
      : client = client ?? http.Client(),
        vault = vault ?? SecureVault(),
        now = now ?? DateTime.now;

  static const intervals = [5, 10, 14];

  final http.Client client;
  final Vault vault;
  final DateTime Function() now;

  String renderKey = '';
  String adminToken = '';
  String serverUrl = '';
  String serviceId = '';

  List<Service> services = [];
  List<Deploy> deploys = [];
  List<Database> databases = [];
  List<RequestLog> requests = [];
  Stats? stats;
  List<Account> accounts = [];
  final pings = <Ping>[];

  String? renderError;
  String? adminError;
  DateTime? updatedAt;
  bool loading = false;

  bool auto = true;
  int interval = 10;
  DateTime? _nextPing;
  Timer? _timer;
  bool _disposed = false;
  int _generation = 0;

  Service? get service {
    for (final s in services) {
      if (s.id == serviceId) return s;
    }
    return null;
  }

  /// Адрес сервера: заданный вручную или из выбранного сервиса Render.
  Uri? get base {
    final raw = serverUrl.isNotEmpty ? serverUrl : service?.url ?? '';
    final uri = Uri.tryParse(raw.trim());
    return uri != null && uri.hasScheme && uri.host.isNotEmpty ? uri : null;
  }

  bool get configured => renderKey.isNotEmpty || (adminToken.isNotEmpty && serverUrl.isNotEmpty);

  int get remaining => _nextPing == null ? 0 : _nextPing!.difference(now()).inSeconds.clamp(0, interval * 60);
  DateTime? get nextPing => _nextPing;

  int get serverErrors => requests.where((r) => r.status >= 500).length;

  List<Incident> get incidents {
    final result = <Incident>[
      if (pings.isNotEmpty && !pings.first.ok)
        Incident('Сервер не проходит проверку',
            pings.first.status == null ? 'Нет ответа' : 'HTTP ${pings.first.status}', pings.first.at, high: true),
      for (final d in deploys.take(5))
        if (d.failed) Incident('Деплой не удался', d.message, d.at, high: true),
    ];
    final groups = <String, List<RequestLog>>{};
    for (final r in requests.where((r) => r.status >= 500)) {
      groups.putIfAbsent('${r.status} ${r.method} ${r.path}', () => []).add(r);
    }
    final sorted = groups.entries.toList()..sort((a, b) => b.value.length.compareTo(a.value.length));
    for (final g in sorted) {
      result.add(Incident(g.key, 'Повторов в журнале: ${g.value.length}', g.value.first.at, high: g.value.length >= 10));
    }
    for (final db in databases) {
      final days = db.expiresAt?.difference(now()).inDays;
      if (days != null && days <= 30) {
        result.add(Incident('База ${db.name} истекает', 'Осталось дней: $days', db.expiresAt, high: days <= 7));
      }
    }
    return result;
  }

  Future<void> init() async {
    renderKey = await vault.read('render_key') ?? '';
    adminToken = await vault.read('admin_token') ?? '';
    serverUrl = await vault.read('server_url') ?? '';
    serviceId = await vault.read('service_id') ?? '';
    final saved = int.tryParse(await vault.read('interval') ?? '');
    if (intervals.contains(saved)) interval = saved!;
    auto = await vault.read('auto') != 'false';
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    await refresh();
  }

  Future<void> save({required String render, required String token, required String url}) async {
    renderKey = render.trim();
    adminToken = token.trim();
    serverUrl = url.trim();
    await vault.write('render_key', renderKey);
    await vault.write('admin_token', adminToken);
    await vault.write('server_url', serverUrl);
    _reset();
    await refresh();
  }

  Future<void> selectService(String id) async {
    serviceId = id;
    await vault.write('service_id', id);
    _reset();
    await refresh();
  }

  void _reset() {
    _generation++;
    loading = false;
    services = [];
    deploys = [];
    databases = [];
    requests = [];
    accounts = [];
    stats = null;
    pings.clear();
    updatedAt = null;
    _nextPing = null;
  }

  Future<void> refresh() async {
    if (loading) return;
    final generation = _generation;
    loading = true;
    renderError = adminError = null;
    _notify();

    if (renderKey.isNotEmpty) {
      final api = RenderApi(client, renderKey);
      try {
        final found = await api.services();
        if (generation != _generation) return;
        services = found;
        if (service == null && found.isNotEmpty) serviceId = _pick(found).id;
      } on Object catch (e) {
        if (generation != _generation) return;
        renderError = _describe(e, 'Render');
      }
      final s = service;
      if (s != null) {
        Future<void> load<T>(Future<T> request, void Function(T) apply) async {
          try {
            final value = await request;
            if (generation == _generation) apply(value);
          } on Object catch (e) {
            if (generation == _generation) renderError = _describe(e, 'Render');
          }
        }

        await Future.wait([
          load(api.deploys(s.id), (v) => deploys = v),
          load(api.databases(), (v) => databases = v),
          load(api.requests(s), (v) => requests = v),
        ]);
      }
    }
    if (generation != _generation) return;
    await ping();

    final url = base;
    if (adminToken.isNotEmpty && url != null) {
      final api = AdminApi(client, url, adminToken);
      try {
        final s = await api.stats();
        final a = await api.accounts();
        if (generation != _generation) return;
        stats = s;
        accounts = a;
      } on Object catch (e) {
        if (generation != _generation) return;
        stats = null;
        accounts = [];
        adminError = e is ApiException && e.status == 404
            ? 'На этом сервере ещё нет админ-эндпоинтов'
            : _describe(e, 'Сервер');
      }
    }
    if (generation != _generation) return;
    loading = false;
    if (configured) updatedAt = now();
    _notify();
  }

  static String _describe(Object e, String who) => e is ApiException ? e.message : '$who: непонятный ответ';

  static Service _pick(List<Service> all) {
    for (final name in ['flowly-api-v2', 'flowly-api']) {
      for (final s in all) {
        if (s.name == name) return s;
      }
    }
    return all.first;
  }

  Future<void> ping() async {
    final url = base;
    if (url == null) return;
    _nextPing = now().add(Duration(minutes: interval));
    final generation = _generation;
    final watch = Stopwatch()..start();
    int? status;
    try {
      // Бесплатный сервис Render просыпается около минуты.
      status = (await client.get(url.replace(path: '/health')).timeout(const Duration(seconds: 70))).statusCode;
    } on Object {
      status = null;
    }
    if (generation != _generation) return;
    pings.insert(0, Ping(now(), status, watch.elapsedMilliseconds));
    if (pings.length > 50) pings.removeLast();
    _notify();
  }

  void tick() {
    if (auto && _nextPing != null && !now().isBefore(_nextPing!)) {
      unawaited(ping());
    } else {
      _notify();
    }
  }

  void setAuto(bool value) {
    auto = value;
    if (value) _nextPing = now().add(Duration(minutes: interval));
    unawaited(vault.write('auto', '$value'));
    _notify();
  }

  void setInterval(int minutes) {
    interval = minutes;
    _nextPing = now().add(Duration(minutes: minutes));
    unawaited(vault.write('interval', '$minutes'));
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    client.close();
    super.dispose();
  }
}
