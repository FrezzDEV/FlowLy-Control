import 'package:flutter/material.dart';

import '../data.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, required this.onBell, required this.unread});

  final VoidCallback onBell;
  final bool unread;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _period = '24 часа';

  Widget _incident(Incident i) => InkWell(
        onTap: () => showList(context, i.title, [
          (i.open ? 'Открыт' : 'Решён', '${i.time} · ${i.high ? 'высокий' : 'средний'} приоритет'),
          ('Подробности', i.detail),
        ]),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(children: [
            Row(children: [
              Pill(
                i.open ? (i.high ? 'Высокий' : 'Средний') : 'Решён',
                dot: false,
                color: i.open ? C.orange : C.green,
                background: !i.open
                    ? const Color(0xFF1E3029)
                    : i.high
                        ? const Color(0xFF58401D)
                        : const Color(0xFF39332E),
              ),
              const Spacer(),
              Text(i.time, style: ts(11, color: C.faint)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(i.title, style: ts(14, weight: 700)),
                  Text(i.detail, style: ts(11, color: C.faint)),
                ]),
              ),
              const AppIcon(Ico.chevronRight, size: 18, color: C.faint),
            ]),
          ]),
        ),
      );

  Widget _queue(Ico icon, String title, String subtitle, List<(String, String)> items, String count) => ListRow(
        onTap: () => showList(context, title, items),
        leading: AppIcon(icon),
        title: title,
        subtitle: subtitle,
        trailing: Text(count, style: ts(12, color: C.orange, weight: 800)),
      );

  @override
  Widget build(BuildContext context) {
    final shown = _period == '24 часа' ? incidents.where((i) => i.open).toList() : incidents;
    return PageFrame(
      title: 'События',
      subtitle: 'Сбои, обращения и модерация',
      onBell: widget.onBell,
      unread: widget.unread,
      period: PeriodPicker(value: _period, options: const ['24 часа', '7 дней'], onChanged: (v) => setState(() => _period = v)),
      children: [
        const CardPair(
          StatCard('Открытые инциденты', '2', 'Требуют внимания', noteColor: C.orange),
          StatCard('Ошибки API', '0,8%', '−0,2 п.п. к вчера', noteColor: C.green),
        ),
        SectionHeader(
          'Инциденты',
          trailing: 'Все ${incidents.length}',
          onTap: () => showList(context, 'Все инциденты', [
            for (final i in incidents) (i.title, '${i.time} · ${i.open ? 'открыт' : 'решён'}'),
          ]),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          child: Column(children: [
            for (var n = 0; n < shown.length; n++) ...[
              if (n > 0) const Divider(height: 1, color: C.border),
              _incident(shown[n]),
            ],
          ]),
        ),
        const SectionHeader('Обращения и качество'),
        ListCard(rows: [
          _queue(Ico.ticket, 'Поддержка пользователей', 'Новые запросы и обратная связь', supportTickets, '3 новых'),
          _queue(Ico.shield, 'Жалобы на контент', 'Очередь модерации', complaints, '2 новых'),
        ]),
        SectionHeader(
          'Журнал системы',
          trailing: 'Открыть журнал',
          onTap: () => showList(context, 'Журнал системы', [
            for (final e in systemLog) (e.title, '${e.time} · ${e.detail}'),
          ]),
        ),
        ListCard(rows: [
          for (final e in systemLog)
            ListRow(
              leading: AppIcon(e.code ? Ico.code : Ico.check, color: e.code ? C.muted : C.green),
              title: e.title,
              subtitle: e.detail,
              trailing: Text(e.time, style: ts(11, color: C.faint)),
            ),
        ]),
      ],
    );
  }
}
