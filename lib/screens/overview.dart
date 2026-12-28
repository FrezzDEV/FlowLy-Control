import 'dart:math';

import 'package:flutter/material.dart';

import '../api.dart';
import '../charts.dart';
import '../format.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

/// Сетка графика с «круглым» верхом.
List<int> ticksFor(Iterable<int> values) {
  final top = values.fold(1, max);
  final step = max(1, (top / 3).ceil());
  return [0, step, step * 2, step * 3];
}

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key, required this.frame, required this.onInfrastructure});

  final Frame frame;
  final VoidCallback onInfrastructure;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  int _days = 7;

  Widget _chart(Stats stats) {
    final days = stats.days.sublist(max(0, stats.days.length - _days));
    final ticks = ticksFor(days.map((d) => d.active));
    final labels = _days == 7 ? days : [for (var i = 0; i < days.length; i += 7) days[i]];
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        LineChart(
          values: [for (final d in days) d.active.toDouble()],
          min: 0,
          max: ticks.last.toDouble(),
          ticks: ticks,
        ),
        const SizedBox(height: 3),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final d in labels) Text(d.label, style: ts(10, color: C.faint)),
          ]),
        ),
        const SizedBox(height: 11),
        Text('Активные пользователи / сутки (UTC)', style: ts(11, color: C.muted)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.frame.store;
    final s = store.stats;
    final ping = store.pings.firstOrNull;
    return PageFrame(
      frame: widget.frame,
      title: 'Обзор',
      subtitle: 'Пульс проекта · сегодня',
      period: PeriodPicker(
        value: '$_days дней',
        options: const ['7 дней', '30 дней'],
        onChanged: (v) => setState(() => _days = int.parse(v.split(' ').first)),
      ),
      children: [
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Pill('Сейчас онлайн'),
              Spacer(),
              AppIcon(Ico.headphones, size: 24, color: C.green),
            ]),
            Row(children: [
              SizedBox(
                width: 112,
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(number(s?['online']), style: ts(46, weight: 800)),
                ),
              ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('События за 5 минут', style: ts(14, weight: 700)),
                  Text('Комнат сейчас: ${number(s?['rooms_active'])}', style: ts(12, color: C.muted)),
                ]),
              ),
            ]),
            const SizedBox(height: 8),
          ]),
        ),
        const SizedBox(height: 11),
        CardPair(
          StatCard('Всего аккаунтов', number(s?['accounts']), s == null ? '' : '+${s['accounts_today']} сегодня',
              noteColor: C.green),
          StatCard('Активны сегодня', number(s?['active_today']), s == null ? '' : 'вчера ${s['active_yesterday']}'),
        ),
        const SizedBox(height: 10),
        CardPair(
          StatCard('Прослушиваний', number(s?['plays_today']), 'сегодня'),
          StatCard('Среднее время', s == null ? '—' : '${s['avg_listen_minutes']} мин', 'на слушателя'),
        ),
        SectionHeader('Динамика аудитории', trailing: '$_days дней'),
        if (s == null) const Empty('Нет данных о пользователях. Подключите админ-API сервера.') else _chart(s),
        const SectionHeader('Инфраструктура'),
        AppCard(
          onTap: widget.onInfrastructure,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: ListRow(
            leading: const AppIcon(Ico.server, size: 22, color: C.green),
            title: store.service?.name ?? store.base?.host ?? 'Сервер не выбран',
            subtitle: ping == null ? 'Ещё не проверялся' : '${ping.ms} мс · ${hm(ping.at)}',
            trailing: Text(
              ping == null ? '—' : (ping.ok ? 'Работает' : 'Сбой'),
              style: ts(12, color: ping?.ok ?? false ? C.green : C.orange, weight: 700),
            ),
          ),
        ),
      ],
    );
  }
}
