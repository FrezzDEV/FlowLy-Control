import 'dart:async';

import 'package:flutter/material.dart';

import '../format.dart';
import '../icons.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class KeepAliveScreen extends StatelessWidget {
  const KeepAliveScreen({super.key, required this.frame, required this.onBack});

  final Frame frame;
  final VoidCallback onBack;

  Future<void> _pickInterval(BuildContext context) async {
    final store = frame.store;
    final minutes = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final m in AppStore.intervals)
            ListRow(
              title: '$m мин',
              trailing: m == store.interval ? const AppIcon(Ico.check, color: C.green) : null,
              onTap: () => Navigator.pop(sheet, m),
            ),
        ]),
      ),
    );
    if (minutes != null) store.setInterval(minutes);
  }

  @override
  Widget build(BuildContext context) {
    final store = frame.store;
    final ping = store.pings.firstOrNull;
    final running = store.auto && store.nextPing != null;
    final left = store.remaining;
    final countdown = running
        ? [left ~/ 60, left % 60].map((v) => '$v'.padLeft(2, '0')).join(':')
        : '—';
    return PageFrame(
      frame: frame,
      title: 'Render Keep Alive',
      subtitle: '${store.base?.host ?? 'сервер не выбран'} · /health',
      onBack: onBack,
      children: [
        AppCard(
          child: Row(children: [
            SizedBox.square(
              dimension: 112,
              child: Stack(fit: StackFit.expand, children: [
                CircularProgressIndicator(
                  value: running ? left / (store.interval * 60) : 0,
                  strokeWidth: 6,
                  color: C.green,
                  backgroundColor: C.track,
                ),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(countdown, style: ts(25, weight: 800)),
                  Text(running ? 'до проверки' : 'пауза', style: ts(10, color: C.muted)),
                ]),
              ]),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Следующий запрос', style: ts(12, color: C.muted)),
                Text(running ? hms(store.nextPing) : '—', style: ts(20, weight: 800)),
                const SizedBox(height: 5),
                Text('Последний ответ', style: ts(12, color: C.muted)),
                Text(
                  ping == null ? '—' : '${ping.status ?? 'нет ответа'} · ${ping.ms} мс',
                  style: ts(14, color: ping?.ok ?? false ? C.green : C.orange, weight: 800),
                ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Text(
          'Проверки идут только пока приложение открыто. Для круглосуточной работы нужен внешний планировщик.',
          style: ts(11, color: C.orange),
        ),
        const SectionHeader('Настройки'),
        ListCard(rows: [
          ListRow(
            leading: const AppIcon(Ico.activity, color: C.green),
            title: 'Автопроверки',
            trailing: Switch(value: store.auto, onChanged: store.setAuto),
          ),
          ListRow(
            onTap: () => unawaited(_pickInterval(context)),
            leading: const AppIcon(Ico.clock),
            title: 'Интервал',
            trailing: Text('${store.interval} мин', style: ts(12, weight: 700)),
          ),
          ListRow(
            onTap: () => unawaited(store.ping()),
            leading: const AppIcon(Ico.arrowRight),
            title: 'Проверить сейчас',
          ),
        ]),
        const SectionHeader('Журнал проверок'),
        if (store.pings.isEmpty)
          const Empty('Проверок ещё не было')
        else
          ListCard(indent: 43, rows: [
            for (final p in store.pings.take(10))
              ListRow(
                leading: AppIcon(p.ok ? Ico.check : Ico.alert, color: p.ok ? C.green : C.orange),
                title: hms(p.at),
                subtitle: '${p.status ?? 'нет ответа'} · ${p.ms} мс',
              ),
          ]),
      ],
    );
  }
}
