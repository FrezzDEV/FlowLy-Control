import 'package:flutter/material.dart';

import '../charts.dart';
import '../data.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key, required this.onBell, required this.unread});

  final VoidCallback onBell;
  final bool unread;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  static const _filters = ['Все', 'Онлайн', 'Новые', 'Ограничены'];

  final _accounts = [
    Account('0421', status: 'Онлайн'),
    Account('0178', status: 'Новый'),
    Account('0916', status: 'Неактивен'),
  ];
  String _period = '30 дней';
  String _filter = 'Все';
  String _query = '';
  bool _sortById = false;

  List<Account> get _visible {
    final q = _query.trim().toLowerCase();
    final list = _accounts.where((a) {
      final byFilter = switch (_filter) {
        'Онлайн' => a.status == 'Онлайн',
        'Новые' => a.status == 'Новый',
        'Ограничены' => a.restricted,
        _ => true,
      };
      return byFilter && a.name.contains(q);
    }).toList();
    if (_sortById) list.sort((a, b) => a.id.compareTo(b.id));
    return list;
  }

  void _details(Account a) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.name, style: ts(20, weight: 700)),
            Text('ID ${a.id} · версия 3.0 · ${a.status}', style: ts(12, color: C.muted)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  setState(() => a.restricted = !a.restricted);
                  Navigator.pop(sheet);
                },
                child: Text(a.restricted ? 'Снять ограничение' : 'Ограничить аккаунт'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chart = registrations[_period]!;
    final visible = _visible;
    return PageFrame(
      title: 'Пользователи',
      subtitle: 'Аудитория и управление аккаунтами',
      onBell: widget.onBell,
      unread: widget.unread,
      period: PeriodPicker(value: _period, options: registrations.keys.toList(), onChanged: (v) => setState(() => _period = v)),
      children: [
        AppCard(
          padding: const EdgeInsets.all(13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Зарегистрировано', style: ts(12, color: C.muted, weight: 600))),
              Text('+31 сегодня', style: ts(12, color: C.green, weight: 700)),
            ]),
            Text('1 284', style: ts(39, weight: 800)),
            const Divider(height: 14, color: C.border),
            Row(children: [
              Expanded(child: Text('Подтверждено', style: ts(12, color: C.muted))),
              Text('1 064 · 83%', style: ts(12, color: C.green, weight: 700)),
            ]),
          ]),
        ),
        const SizedBox(height: 11),
        const CardPair(
          StatCard('Гостевые установки', '2 431', 'отдельно от аккаунтов'),
          StatCard('Активны сегодня', '386', '96 онлайн', noteColor: C.green),
        ),
        SectionHeader('Рост регистраций', trailing: chart.title),
        AppCard(child: BarChart(values: chart.values, labels: chart.labels)),
        const SectionHeader('Аккаунты', trailing: '1 284 записи'),
        Row(children: [
          Expanded(
            child: SizedBox(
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
          ),
          const SizedBox(width: 8),
          SquareButton(
            label: 'Сортировать по ID',
            filled: _sortById,
            onTap: () => setState(() => _sortById = !_sortById),
            child: AppIcon(Ico.sliders, color: _sortById ? C.green : C.muted),
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final f in _filters)
            Material(
              color: f == _filter ? const Color(0xFFDDE2E4) : C.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: const BorderSide(color: C.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() => _filter = f),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Text(f, style: ts(11, color: f == _filter ? C.bg : C.text, weight: f == _filter ? 800 : 500)),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        if (visible.isEmpty)
          AppCard(child: Text('Никого не найдено', style: ts(12, color: C.muted)))
        else
          ListCard(rows: [
            for (final a in visible)
              ListRow(
                onTap: () => _details(a),
                leading: const CircleAvatar(radius: 14, backgroundColor: C.chip, child: AppIcon(Ico.user, size: 16)),
                title: a.name,
                subtitle: 'ID ${a.id} · 3.0',
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    a.restricted ? 'Ограничен' : a.status,
                    style: ts(11,
                        weight: 700,
                        color: a.restricted
                            ? C.orange
                            : switch (a.status) { 'Онлайн' => C.green, 'Новый' => C.text, _ => C.muted }),
                  ),
                  const SizedBox(width: 8),
                  const AppIcon(Ico.chevronRight, size: 16),
                ]),
              ),
          ]),
      ],
    );
  }
}
