import 'package:flutter/material.dart';

import '../charts.dart';
import '../data.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key, required this.onBell, required this.unread, required this.onInfrastructure});

  final VoidCallback onBell;
  final bool unread;
  final VoidCallback onInfrastructure;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  String _period = '7 дней';

  @override
  Widget build(BuildContext context) {
    final series = audience[_period]!;
    return PageFrame(
      title: 'Обзор',
      subtitle: 'Пульс проекта · сегодня',
      onBell: widget.onBell,
      unread: widget.unread,
      period: PeriodPicker(value: _period, options: audience.keys.toList(), onChanged: (v) => setState(() => _period = v)),
      children: [
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Pill('Сейчас онлайн'),
              Spacer(),
              AppIcon(Ico.headphones, size: 24, color: C.green),
            ]),
            Row(children: [
              SizedBox(width: 112, child: Text('96', style: ts(46, weight: 800))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('67 слушают музыку', style: ts(15, weight: 700)),
                  Text('29 не слушают', style: ts(12, color: C.muted)),
                ]),
              ),
            ]),
            const SizedBox(height: 8),
          ]),
        ),
        const SizedBox(height: 11),
        const CardPair(
          StatCard('Всего аккаунтов', '1 284', '+31 сегодня', noteColor: C.green),
          StatCard('Активны сегодня', '386', '+8% к вчера', noteColor: C.green),
        ),
        const SizedBox(height: 10),
        const CardPair(
          StatCard('Прослушиваний', '5 702', 'сегодня'),
          StatCard('Среднее время', '38 мин', '+6 мин к вчера', noteColor: C.green),
        ),
        SectionHeader('Динамика аудитории', trailing: _period),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 8),
            LineChart(values: series.values, min: 100, max: 400, ticks: const [100, 200, 300, 400]),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (final l in series.labels) Text(l, style: ts(10, color: C.faint)),
              ]),
            ),
            const SizedBox(height: 11),
            Row(children: [
              const CircleAvatar(radius: 4, backgroundColor: C.green),
              const SizedBox(width: 7),
              Text('Активные пользователи / сутки', style: ts(11, color: C.muted)),
            ]),
          ]),
        ),
        const SectionHeader('Инфраструктура'),
        AppCard(
          onTap: widget.onInfrastructure,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: ListRow(
            leading: const AppIcon(Ico.server, size: 22, color: C.green),
            title: 'API v2 + База данных',
            subtitle: '134 мс · ошибок 0,8%',
            trailing: Text('Работает', style: ts(12, color: C.green, weight: 700)),
          ),
        ),
      ],
    );
  }
}
