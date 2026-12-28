import 'dart:math';

import 'package:flutter/material.dart';

import '../api.dart';
import '../charts.dart';
import '../format.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key, required this.frame});

  final Frame frame;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  static const _filters = ['Все', 'Онлайн', 'Новые'];

  int _days = 7;
  String _filter = 'Все';
  String _query = '';

  List<Account> get _visible {
    final q = _query.trim().toLowerCase();
    return widget.frame.store.accounts.where((a) {
      final byFilter = switch (_filter) { 'Онлайн' => a.online, 'Новые' => a.isNew, _ => true };
      return byFilter && (a.username.toLowerCase().contains(q) || '${a.id}' == q);
    }).toList();
  }

  Widget _chart(Stats s) {
    final days = s.days.sublist(max(0, s.days.length - _days));
    // 30 дней складываются в пятидневки, чтобы подписи помещались.
    final step = _days == 7 ? 1 : 5;
    final values = <int>[];
    final labels = <String>[];
    for (var i = 0; i < days.length; i += step) {
      values.add(days.skip(i).take(step).fold(0, (sum, d) => sum + d.registrations));
      labels.add(days[i].label);
    }
    return AppCard(child: BarChart(values: values, labels: labels));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.frame.store.stats;
    final visible = _visible;
    final percent = s == null || s['accounts'] == 0 ? 0 : (s['verified'] * 100 / s['accounts']).round();
    return PageFrame(
      frame: widget.frame,
      title: 'Пользователи',
      subtitle: 'Аудитория и аккаунты',
      period: PeriodPicker(
        value: '$_days дней',
        options: const ['7 дней', '30 дней'],
        onChanged: (v) => setState(() => _days = int.parse(v.split(' ').first)),
      ),
      children: [
        AppCard(
          padding: const EdgeInsets.all(13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Зарегистрировано', style: ts(12, color: C.muted, weight: 600))),
              if (s != null) Text('+${s['accounts_today']} сегодня', style: ts(12, color: C.green, weight: 700)),
            ]),
            Text(number(s?['accounts']), style: ts(39, weight: 800)),
            const Divider(height: 14, color: C.border),
            Row(children: [
              Expanded(child: Text('Вход через Firebase', style: ts(12, color: C.muted))),
              Text(s == null ? '—' : '${number(s['verified'])} · $percent%', style: ts(12, color: C.green, weight: 700)),
            ]),
          ]),
        ),
        const SizedBox(height: 11),
        CardPair(
          StatCard('Гостевые установки', number(s?['guests']), 'отдельно от аккаунтов'),
          StatCard('Активны сегодня', number(s?['active_today']), s == null ? '' : '${s['online']} онлайн',
              noteColor: C.green),
        ),
        SectionHeader('Рост регистраций', trailing: '$_days дней'),
        if (s == null) const Empty('Нет данных. Подключите админ-API сервера.') else _chart(s),
        SectionHeader('Аккаунты', trailing: s == null ? null : 'последние ${widget.frame.store.accounts.length}'),
        SizedBox(
          height: 40,
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            style: ts(13),
            decoration: InputDecoration(
              hintText: 'Никнейм или ID',
              hintStyle: ts(13, color: C.muted),
              filled: true,
              fillColor: C.card,
              contentPadding: EdgeInsets.zero,
              prefixIcon: const Padding(padding: EdgeInsets.all(11), child: AppIcon(Ico.search, size: 18)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: C.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: C.green),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final f in _filters)
            ChoiceChip(
              label: Text(f, style: ts(11, color: f == _filter ? C.bg : C.text, weight: 700)),
              selected: f == _filter,
              showCheckmark: false,
              selectedColor: const Color(0xFFDDE2E4),
              backgroundColor: C.card,
              onSelected: (_) => setState(() => _filter = f),
            ),
        ]),
        const SizedBox(height: 10),
        if (visible.isEmpty)
          const Empty('Никого не найдено')
        else
          ListCard(rows: [
            for (final a in visible.take(50))
              ListRow(
                onTap: () => showList(context, a.username, [
                  ('ID ${a.id}', a.verified ? 'Вход через Firebase' : 'Локальный аккаунт'),
                  ('Регистрация', date(a.createdAt)),
                  ('Последнее событие', when(a.lastSeenAt)),
                ]),
                leading: const CircleAvatar(radius: 14, backgroundColor: C.chip, child: AppIcon(Ico.user, size: 16)),
                title: a.username,
                subtitle: 'ID ${a.id}',
                trailing: Text(
                  a.online ? 'Онлайн' : (a.isNew ? 'Новый' : when(a.lastSeenAt)),
                  style: ts(11, weight: 700, color: a.online ? C.green : C.muted),
                ),
              ),
          ]),
      ],
    );
  }
}
