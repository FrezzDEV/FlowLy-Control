import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../charts.dart';
import '../data.dart';
import '../icons.dart';
import '../theme.dart';
import '../widgets.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key, required this.onBell, required this.unread});

  final VoidCallback onBell;
  final bool unread;

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  String _period = 'Месяц';

  Future<void> _export() async {
    await Clipboard.setData(ClipboardData(text: financeCsv()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV за месяц скопирован в буфер обмена')));
  }

  @override
  Widget build(BuildContext context) {
    final month = _period == 'Месяц';
    return PageFrame(
      title: 'Финансы',
      subtitle: 'Донаты и стоимость инфраструктуры',
      onBell: widget.onBell,
      unread: widget.unread,
      period: PeriodPicker(value: _period, options: const ['Месяц', 'Квартал'], onChanged: (v) => setState(() => _period = v)),
      children: [
        AppCard(
          padding: const EdgeInsets.all(13),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Оплата серверов', style: ts(12, color: C.muted, weight: 700)),
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Text(month ? r'$86' : r'$248', style: ts(39, weight: 800)),
              const SizedBox(width: 20),
              Expanded(child: Text(month ? r'из $120 / мес' : r'из $360 / кв', style: ts(15, color: C.muted, weight: 700))),
              Text(month ? '72%' : '69%', style: ts(21, color: C.green, weight: 800)),
            ]),
            ProgressLine(month ? 86 / 120 : 248 / 360),
            const SizedBox(height: 16),
            Text(month ? r'До цели осталось $34' : r'До цели осталось $112', style: ts(13, color: C.orange, weight: 800)),
            Text('Без платного доступа к музыке', style: ts(10, color: C.faint)),
          ]),
        ),
        const SizedBox(height: 11),
        const CardPair(
          StatCard('Сторонники', '28', '+4 за месяц', noteColor: C.green),
          StatCard('Донаты сегодня', r'$8', '3 платежа'),
        ),
        SectionHeader('Расходы по сервисам', trailing: month ? r'$120 / мес' : r'$360 / кв'),
        AppCard(
          padding: const EdgeInsets.fromLTRB(13, 9, 13, 18),
          child: Column(children: [
            for (final (name, sum) in expenses)
              Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Column(children: [
                  Row(children: [
                    Expanded(child: Text(name, style: ts(13, weight: 700))),
                    Text('\$${month ? sum : sum * 3}', style: ts(13, weight: 800)),
                  ]),
                  const SizedBox(height: 6),
                  ProgressLine(sum / 120, color: C.bar),
                ]),
              ),
          ]),
        ),
        SectionHeader('Поступления', trailing: month ? '4 недели' : '3 месяца'),
        AppCard(
          child: BarChart(
            values: month ? donationsByWeek : const [74, 88, 86],
            labels: month ? const ['Нед. 1', 'Нед. 2', 'Нед. 3', 'Нед. 4'] : const ['Окт', 'Ноя', 'Дек'],
            prefix: r'$',
            barWidth: 43,
            maxBarHeight: 56,
            color: C.dimGreen,
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: const Color(0xFF19211E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFF384C40)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _export,
            child: SizedBox(
              height: 36,
              child: Stack(alignment: Alignment.center, children: [
                const Positioned(left: 15, child: AppIcon(Ico.download, color: C.green)),
                Text('Экспорт отчёта', style: ts(13, color: C.green, weight: 800)),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}
