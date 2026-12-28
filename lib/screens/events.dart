import 'package:flutter/material.dart';

import '../format.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key, required this.frame});

  final Frame frame;

  @override
  Widget build(BuildContext context) {
    final store = frame.store;
    final incidents = store.incidents;
    final s = store.stats;
    final log = store.requests.take(5).toList();
    return PageFrame(
      frame: frame,
      title: 'События',
      subtitle: 'Сбои, жалобы и журнал',
      children: [
        CardPair(
          StatCard('Проблемы', store.configured ? '${incidents.length}' : '—', 'по данным Render',
              noteColor: incidents.isEmpty ? C.muted : C.orange),
          StatCard('Жалобы на ИИ', number(s?['reports_pending']), 'ожидают разбора'),
        ),
        const SectionHeader('Инциденты'),
        if (incidents.isEmpty)
          Empty(store.configured ? 'Проблем не найдено' : 'Нет данных')
        else
          ListCard(rows: [
            for (final i in incidents.take(8))
              ListRow(
                leading: AppIcon(Ico.alert, color: i.high ? C.orange : C.muted),
                title: i.title,
                subtitle: '${i.detail} · ${when(i.at)}',
              ),
          ]),
        const SectionHeader('Жалобы на треки'),
        if (s == null || s.reports.isEmpty)
          Empty(s == null ? 'Нет данных. Подключите админ-API сервера.' : 'Жалоб нет')
        else
          ListCard(rows: [
            for (final r in s.reports.take(10))
              ListRow(
                leading: const AppIcon(Ico.shield),
                title: '${r['artist']} — ${r['title']}',
                subtitle: '${r['reason']} · ${r['status']}',
              ),
          ]),
        SectionHeader(
          'Журнал запросов',
          trailing: store.requests.isEmpty ? null : 'Открыть журнал',
          onTap: store.requests.isEmpty
              ? null
              : () => showList(context, 'Журнал запросов', [
                    for (final r in store.requests) ('${r.status} ${r.method} ${r.path}', when(r.at)),
                  ]),
        ),
        if (log.isEmpty)
          const Empty('Нет записей')
        else
          ListCard(rows: [
            for (final r in log)
              ListRow(
                leading: AppIcon(r.status < 400 ? Ico.check : Ico.alert, color: r.status < 400 ? C.green : C.orange),
                title: '${r.status} ${r.method}',
                subtitle: r.path,
                trailing: Text(hm(r.at), style: ts(11, color: C.faint)),
              ),
          ]),
      ],
    );
  }
}
