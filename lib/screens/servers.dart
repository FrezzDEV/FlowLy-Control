import 'package:flutter/material.dart';

import '../charts.dart';
import '../data.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class ServersScreen extends StatefulWidget {
  const ServersScreen({super.key, required this.onBell, required this.unread, required this.onKeepAlive});

  final VoidCallback onBell;
  final bool unread;
  final VoidCallback onKeepAlive;

  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen> {
  String _period = '1 час';

  Widget _load(String name, int percent, Color color) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Column(children: [
          Row(children: [
            Expanded(child: Text(name, style: ts(12, color: C.muted, weight: 700))),
            Text('$percent%', style: ts(12, weight: 700)),
          ]),
          const SizedBox(height: 3),
          ProgressLine(percent / 100, color: color),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final data = requests[_period]!;
    return PageFrame(
      title: 'Серверы',
      subtitle: 'Render · API v2 · PostgreSQL',
      onBell: widget.onBell,
      unread: widget.unread,
      period: PeriodPicker(value: _period, options: requests.keys.toList(), onChanged: (v) => setState(() => _period = v)),
      children: [
        AppCard(
          key: const Key('keepAliveEntry'),
          onTap: widget.onKeepAlive,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Pill('В работе'),
            const SizedBox(height: 4),
            Row(children: [
              SizedBox(width: 115, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('99,9%', style: ts(29, weight: 800)))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Доступность за 30 дней', style: ts(12, color: C.muted)),
                  Text('Последняя проверка: 2 с назад', style: ts(11, color: C.green)),
                ]),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 10),
        const CardPair(
          StatCard('Средний ответ', '134 мс', 'p95: 312 мс'),
          StatCard('Запросы / сек', '8,2', 'Ошибки 0,8%', noteColor: C.orange),
        ),
        const SectionHeader('FlowLy API v2', trailing: 'Service · Render'),
        AppCard(
          onTap: widget.onKeepAlive,
          child: Column(children: [
            _load('CPU', 42, C.green),
            _load('Память', 68, C.orange),
            _load('Диск', 38, C.green),
          ]),
        ),
        SectionHeader('Запросы / мин', trailing: data.note),
        AppCard(
          child: Column(children: [
            const SizedBox(height: 2),
            LineChart(values: data.series.values, min: 100, max: 550, ticks: const [100, 325, 550], height: 80),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 25),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (final l in data.series.labels) Text(l, style: ts(10, color: C.faint)),
              ]),
            ),
          ]),
        ),
        const SectionHeader('База данных', trailing: 'PostgreSQL'),
        AppCard(
          child: Row(children: [
            const AppIcon(Ico.database, size: 22, color: C.green),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('14 / 50 соединений', style: ts(14, weight: 700)),
                Text('Диск: 2,1 / 10 ГБ', style: ts(12, color: C.muted)),
                const SizedBox(height: 7),
                const ProgressLine(0.28),
              ]),
            ),
          ]),
        ),
      ],
    );
  }
}
