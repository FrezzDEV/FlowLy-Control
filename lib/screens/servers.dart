import 'package:flutter/material.dart';

import '../format.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class ServersScreen extends StatelessWidget {
  const ServersScreen({super.key, required this.frame, required this.onKeepAlive});

  final Frame frame;
  final VoidCallback onKeepAlive;

  @override
  Widget build(BuildContext context) {
    final store = frame.store;
    final service = store.service;
    final ping = store.pings.firstOrNull;
    final ok = store.pings.where((p) => p.ok).toList();
    final average = ok.isEmpty ? null : ok.fold(0, (s, p) => s + p.ms) ~/ ok.length;
    final total = store.requests.length;
    final rate = total == 0 ? '—' : '${(store.serverErrors * 100 / total).toStringAsFixed(1).replaceAll('.', ',')}%';
    return PageFrame(
      frame: frame,
      title: 'Серверы',
      subtitle: 'Render · ${service?.name ?? store.base?.host ?? 'не выбран'}',
      children: [
        AppCard(
          key: const Key('keepAliveEntry'),
          onTap: onKeepAlive,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Pill(
              service?.suspended ?? false
                  ? 'Приостановлен'
                  : ping == null
                      ? 'Не проверен'
                      : (ping.ok ? 'В работе' : 'Сбой'),
              color: ping?.ok ?? false ? C.green : C.orange,
            ),
            const SizedBox(height: 6),
            Text(
              ping == null ? 'Проверки ещё не было' : 'Последняя проверка ${hms(ping.at)}',
              style: ts(13, weight: 700),
            ),
            Text('Keep Alive и журнал проверок →', style: ts(11, color: C.green)),
          ]),
        ),
        const SizedBox(height: 10),
        CardPair(
          StatCard('Средний ответ', average == null ? '—' : '$average мс', 'по проверкам /health'),
          StatCard('Ошибки 5xx', rate, total == 0 ? 'нет записей' : '${store.serverErrors} из $total за час',
              noteColor: store.serverErrors > 0 ? C.orange : C.muted),
        ),
        const SectionHeader('Сервис', trailing: 'Render'),
        if (service == null)
          const Empty('Нужен API-ключ Render')
        else
          ListCard(indent: 13, rows: [
            ListRow(title: service.name, subtitle: service.url),
            ListRow(title: 'Тариф ${service.plan}', subtitle: 'Регион ${service.region}'),
          ]),
        const SectionHeader('База данных', trailing: 'PostgreSQL'),
        if (store.databases.isEmpty)
          const Empty('Нет данных')
        else
          ListCard(rows: [
            for (final db in store.databases)
              ListRow(
                leading: const AppIcon(Ico.database, color: C.green),
                title: db.name,
                subtitle: db.expiresAt == null
                    ? 'Тариф ${db.plan}'
                    : 'Тариф ${db.plan} · истекает ${date(db.expiresAt)}',
                trailing: Text(db.status,
                    style: ts(11, weight: 700, color: db.status == 'available' ? C.green : C.orange)),
              ),
          ]),
        const SectionHeader('Деплои'),
        if (store.deploys.isEmpty)
          const Empty('Нет данных')
        else
          ListCard(rows: [
            for (final d in store.deploys.take(5))
              ListRow(
                leading: AppIcon(d.failed ? Ico.alert : Ico.code, color: d.failed ? C.orange : C.muted),
                title: d.message,
                subtitle: '${d.status} · ${when(d.at)}',
              ),
          ]),
      ],
    );
  }
}
