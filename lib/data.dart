// Демо-данные. Для настоящего API замените содержимое этого файла
// на запросы к серверу: экраны читают цифры только отсюда.
import 'package:flutter/foundation.dart';

class Series {
  const Series(this.values, this.labels);
  final List<double> values;
  final List<String> labels;
}

const audience = {
  '7 дней': Series([210, 247, 238, 295, 304, 358, 386], ['21', '22', '23', '24', '25', '26', '27']),
  '30 дней': Series([142, 168, 185, 210, 304, 386], ['28.11', '4.12', '10.12', '16.12', '22.12', '27.12']),
};

const registrations = {
  '30 дней': (title: '7 дней', values: [17, 20, 15, 25, 22, 28, 31], labels: ['21', '22', '23', '24', '25', '26', '27']),
  '90 дней': (title: '3 месяца', values: [312, 405, 488], labels: ['Окт', 'Ноя', 'Дек']),
};

const requests = {
  '1 час': (
    series: Series([170, 220, 190, 280, 250, 320, 260, 210, 380, 350, 410, 360, 495], ['−60 мин', 'Сейчас']),
    note: 'за 60 мин',
  ),
  '24 часа': (
    series: Series([230, 180, 130, 120, 160, 260, 340, 390, 370, 430, 410, 460, 495], ['−24 ч', 'Сейчас']),
    note: 'за 24 ч',
  ),
};

class Account {
  Account(this.id, {required this.status});
  final String id;
  final String status;
  bool restricted = false;

  String get name => 'demo_$id';
}

class Incident {
  const Incident(this.title, this.detail, this.time, {required this.high, this.open = true});
  final String title;
  final String detail;
  final String time;
  final bool high;
  final bool open;
}

const incidents = [
  Incident('Повышенная задержка API', 'p95 > 300 мс · API v2', '23:42', high: true),
  Incident('Рост ошибок внешнего API', 'Проверьте статус источника метаданных', '23:31', high: false),
  Incident('Перезапуск API v2', 'Решён · деплой', '18:05', high: false, open: false),
  Incident('Очередь резервного копирования', 'Решён · PostgreSQL', '09:14', high: false, open: false),
];

const supportTickets = [
  ('Не продолжается очередь', 'demo_0421 · 23:10'),
  ('Вопрос по импорту плейлиста', 'demo_0178 · 21:42'),
  ('Предложение по поиску', 'demo_0916 · 19:05'),
];

const complaints = [
  ('Неверная обложка релиза', 'Трек #5512 · 22:31'),
  ('Дубликат трека', 'Трек #1043 · 17:58'),
];

const systemLog = [
  (title: 'Health check успешен', detail: 'API v2 · 200', time: '23:55', code: false),
  (title: 'Резервная копия завершена', detail: 'PostgreSQL · успешно', time: '23:20', code: false),
  (title: 'Новая сборка', detail: 'Android · CI завершён', time: '22:48', code: true),
];

const expenses = [('API / Compute', 64), ('База данных', 40), ('Домены и мониторинг', 16)];
const donationsByWeek = [12, 19, 23, 32];

String financeCsv() => [
      'Раздел,Показатель,USD',
      for (final (name, sum) in expenses) 'Расходы,$name,$sum',
      for (var i = 0; i < donationsByWeek.length; i++) 'Поступления,Неделя ${i + 1},${donationsByWeek[i]}',
    ].join('\n');

class Check {
  const Check(this.at, this.ms);
  final DateTime at;
  final int ms;
}

String clock(DateTime t) => [t.hour, t.minute, t.second].map((v) => '$v'.padLeft(2, '0')).join(':');

/// Демонстрация расписания проверок. Сетевые запросы не отправляются.
class KeepAliveModel extends ChangeNotifier {
  static const intervals = [5, 10, 14];

  bool auto = true;
  bool notify = true;
  int interval = 10;
  int remaining = 300;
  DateTime now = DateTime(2026, 12, 28, 0, 7, 48);
  final checks = <Check>[
    Check(DateTime(2026, 12, 28, 0, 2, 48), 134),
    Check(DateTime(2026, 12, 27, 23, 52, 48), 152),
  ];

  DateTime get next => now.add(Duration(seconds: remaining));
  double get progress => remaining / (interval * 60);

  void tick() {
    now = now.add(const Duration(seconds: 1));
    if (auto && --remaining <= 0) {
      checks.insert(0, Check(now, 134));
      if (checks.length > 20) checks.removeLast();
      remaining = interval * 60;
    }
    notifyListeners();
  }

  void setAuto(bool value) {
    auto = value;
    if (value) remaining = interval * 60;
    notifyListeners();
  }

  void setNotify(bool value) {
    notify = value;
    notifyListeners();
  }

  void setInterval(int minutes) {
    interval = minutes;
    remaining = minutes * 60;
    notifyListeners();
  }
}
