import 'package:flutter/material.dart';

import '../data.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class KeepAliveScreen extends StatelessWidget {
  const KeepAliveScreen({super.key, required this.model, required this.onBell, required this.unread, required this.onBack});

  final KeepAliveModel model;
  final VoidCallback onBell;
  final bool unread;
  final VoidCallback onBack;

  String get _countdown {
    if (!model.auto) return '—';
    return [model.remaining ~/ 60, model.remaining % 60].map((v) => '$v'.padLeft(2, '0')).join(':');
  }

  Widget _status() => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Pill('Сервер онлайн', background: Color(0xFF1E3029)),
            const Spacer(),
            Text('Тариф Free', style: ts(11, color: C.muted, weight: 700)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            SizedBox.square(
              dimension: 112,
              child: Stack(fit: StackFit.expand, children: [
                CircularProgressIndicator(
                  value: model.auto ? model.progress : 0,
                  strokeWidth: 6,
                  color: C.green,
                  backgroundColor: C.track,
                ),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(_countdown, style: ts(25, weight: 800)),
                  Text(model.auto ? 'до проверки' : 'пауза', style: ts(10, color: C.muted)),
                ]),
              ]),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Следующий запрос', style: ts(12, color: C.muted)),
                Text(model.auto ? clock(model.next) : '—', style: ts(20, weight: 800)),
                const SizedBox(height: 5),
                Text('Последний ответ', style: ts(12, color: C.muted)),
                Text('200 OK · ${model.checks.first.ms} мс', style: ts(14, color: C.green, weight: 800)),
                const SizedBox(height: 5),
                Text('Порог простоя: 15 мин', style: ts(11, color: C.orange, weight: 700)),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
        ]),
      );

  Widget _step(Ico icon, String title, String note, {Color iconColor = C.text, Color noteColor = C.faint}) => Expanded(
        flex: 3,
        child: Column(children: [
          AppIcon(icon, size: 22, color: iconColor),
          const SizedBox(height: 5),
          FittedBox(fit: BoxFit.scaleDown, child: Text(title, style: ts(12, weight: 800))),
          FittedBox(fit: BoxFit.scaleDown, child: Text(note, style: ts(10, color: noteColor))),
        ]),
      );

  Widget _switch(Ico icon, String title, bool value, ValueChanged<bool> onChanged, {Color iconColor = C.muted}) => ListRow(
        leading: AppIcon(icon, color: iconColor),
        title: title,
        trailing: SizedBox(
          height: 28,
          child: FittedBox(
            child: Switch(value: value, onChanged: onChanged, activeThumbColor: C.bg, activeTrackColor: C.green),
          ),
        ),
      );

  Future<void> _pickInterval(BuildContext context) async {
    final minutes = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final m in KeepAliveModel.intervals)
            ListRow(
              title: '$m мин',
              trailing: m == model.interval ? const AppIcon(Ico.check, color: C.green) : null,
              onTap: () => Navigator.pop(sheet, m),
            ),
          const SizedBox(height: 12),
        ]),
      ),
    );
    if (minutes != null) model.setInterval(minutes);
  }

  Widget _check(Check c) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        child: Row(children: [
          const AppIcon(Ico.check, size: 13, color: C.green),
          const SizedBox(width: 9),
          Expanded(child: Text(clock(c.at), style: ts(11, weight: 700))),
          Expanded(child: Text('200 OK', textAlign: TextAlign.center, style: ts(11, color: C.green, weight: 800))),
          Expanded(child: Text('${c.ms} мс', textAlign: TextAlign.end, style: ts(11, color: C.muted, weight: 700))),
        ]),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: model,
        builder: (context, _) => PageFrame(
          title: 'Render Keep Alive',
          subtitle: 'FlowLy API v2 · мониторинг доступности',
          onBell: onBell,
          unread: unread,
          onBack: onBack,
          children: [
            _status(),
            const SectionHeader('Как работает'),
            AppCard(
              child: Row(children: [
                _step(Ico.clock, 'Планировщик', 'вне Render'),
                const AppIcon(Ico.arrowRight, size: 18, color: C.faint),
                _step(Ico.activity, 'GET /health', 'каждые ${model.interval} мин', iconColor: C.green),
                const AppIcon(Ico.arrowRight, size: 18, color: C.faint),
                _step(Ico.server, 'Render', 'ответ 200', noteColor: C.green),
              ]),
            ),
            const SectionHeader('Настройки'),
            ListCard(rows: [
              _switch(Ico.activity, 'Автопроверки', model.auto, model.setAuto, iconColor: C.green),
              ListRow(
                onTap: () => _pickInterval(context),
                leading: const AppIcon(Ico.clock),
                title: 'Интервал',
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('${model.interval} мин', style: ts(12, weight: 700)),
                  const SizedBox(width: 8),
                  const AppIcon(Ico.chevronRight, size: 16, color: C.faint),
                ]),
              ),
              _switch(Ico.bell, 'Уведомлять при сбое', model.notify, model.setNotify),
            ]),
            const SectionHeader('Бесплатные часы Render', trailing: 'Общий лимит'),
            AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text('492 / 750 ч', style: ts(14, weight: 800))),
                  Text('258 ч осталось', style: ts(11, color: C.muted, weight: 700)),
                ]),
                const SizedBox(height: 6),
                const ProgressLine(492 / 750, color: C.orange),
                const SizedBox(height: 5),
                Text('Не гарантия 24/7 · лимит на месяц', style: ts(10, color: C.faint)),
              ]),
            ),
            SectionHeader(
              'Журнал проверок',
              trailing: 'Все →',
              onTap: () => showList(context, 'Журнал проверок', [
                for (final c in model.checks) ('${clock(c.at)} · 200 OK', '${c.ms} мс'),
              ]),
            ),
            ListCard(indent: 35, rows: [for (final c in model.checks.take(2)) _check(c)]),
          ],
        ),
      );
}
