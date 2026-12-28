import 'package:flutter/material.dart';

import '../format.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key, required this.frame});

  final Frame frame;

  @override
  Widget build(BuildContext context) {
    final store = frame.store;
    final rows = <Widget>[
      if (store.service case final s?)
        ListRow(leading: const AppIcon(Ico.server), title: s.name, subtitle: 'Веб-сервис · тариф ${s.plan}'),
      for (final db in store.databases)
        ListRow(
          leading: const AppIcon(Ico.database),
          title: db.name,
          subtitle: db.expiresAt == null
              ? 'PostgreSQL · тариф ${db.plan}'
              : 'PostgreSQL · тариф ${db.plan} · до ${date(db.expiresAt)}',
        ),
    ];
    return PageFrame(
      frame: frame,
      title: 'Финансы',
      subtitle: 'Донаты и инфраструктура',
      children: [
        const SectionHeader('Тарифы Render'),
        if (rows.isEmpty) const Empty('Нужен API-ключ Render') else ListCard(rows: rows),
        const SizedBox(height: 8),
        Text('Суммы счетов приложение не получает — они в Render → Billing.', style: ts(11, color: C.faint)),
        const SectionHeader('Донаты'),
        const Empty('Источник не подключён: в FlowLy пока нет учёта донатов.'),
      ],
    );
  }
}
