import 'package:flutter/material.dart';

import 'format.dart';
import 'icons.dart';
import 'store.dart';
import 'theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(12), this.onTap});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: C.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: C.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: SizedBox(width: double.infinity, child: child)),
        ),
      );
}

class SquareButton extends StatelessWidget {
  const SquareButton({super.key, required this.child, required this.label, this.onTap, this.size = 40, this.filled = false});

  final Widget child;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        label: label,
        child: Material(
          color: filled ? C.chip : C.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
            side: const BorderSide(color: C.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: SizedBox.square(dimension: size, child: Center(child: child))),
        ),
      );
}

/// То, что нужно шапке и содержимому любого экрана.
class Frame {
  const Frame({required this.store, required this.onBell, required this.onSettings, required this.unread});

  final AppStore store;
  final VoidCallback onBell;
  final VoidCallback onSettings;
  final bool unread;
}

/// Общий каркас экрана: шапка, заголовок, разделитель и содержимое.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.frame,
    required this.title,
    required this.subtitle,
    required this.children,
    this.onBack,
    this.period,
  });

  final Frame frame;
  final String title;
  final String subtitle;
  final List<Widget> children;
  final VoidCallback? onBack;
  final Widget? period;

  @override
  Widget build(BuildContext context) {
    final store = frame.store;
    final status = store.loading
        ? 'Обновление…'
        : store.updatedAt == null
            ? 'Не подключено'
            : 'Обновлено ${hm(store.updatedAt)}';
    final errors = [store.renderError, store.adminError].nonNulls.toList();
    return RefreshIndicator(
      onRefresh: store.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        children: [
          Row(children: [
            SquareButton(
              label: onBack == null ? 'FlowLy' : 'Назад',
              onTap: onBack,
              size: 38,
              filled: true,
              child: AppIcon(onBack == null ? Ico.planet : Ico.back, size: onBack == null ? 30 : 20, color: C.text),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('FlowLy Admin', style: ts(16, weight: 700)),
                Text(status, style: ts(10, color: C.faint, weight: 600)),
              ]),
            ),
            SquareButton(label: 'Подключение', onTap: frame.onSettings, child: const AppIcon(Ico.sliders, color: C.text)),
            const SizedBox(width: 8),
            Stack(children: [
              SquareButton(label: 'Уведомления', onTap: frame.onBell, child: const AppIcon(Ico.bell, color: C.text)),
              if (frame.unread)
                const Positioned(top: 5, right: 9, child: CircleAvatar(radius: 3, backgroundColor: C.orange)),
            ]),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FittedBox(fit: BoxFit.scaleDown, child: Text(title, style: ts(27, weight: 700))),
                Text(subtitle, style: ts(12, color: C.muted)),
              ]),
            ),
            if (period != null) Padding(padding: const EdgeInsets.only(left: 8), child: period),
          ]),
          const Padding(padding: EdgeInsets.only(top: 11, bottom: 14), child: Divider(height: 1, color: C.border)),
          if (!store.configured)
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: AppCard(
                onTap: frame.onSettings,
                child: Text('Нажмите, чтобы подключить Render и сервер FlowLy', style: ts(13, color: C.orange, weight: 700)),
              ),
            ),
          for (final e in errors)
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: AppCard(child: Text(e, style: ts(12, color: C.orange, weight: 700))),
            ),
          ...children,
        ],
      ),
    );
  }
}

class Empty extends StatelessWidget {
  const Empty(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => AppCard(child: Text(text, style: ts(12, color: C.muted)));
}

class PeriodPicker extends StatelessWidget {
  const PeriodPicker({super.key, required this.value, required this.options, required this.onChanged});

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
        onSelected: onChanged,
        color: C.card,
        tooltip: 'Период',
        itemBuilder: (_) => [for (final o in options) PopupMenuItem(value: o, child: Text(o, style: ts(13)))],
        child: Container(
          width: 95,
          height: 35,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: C.border),
          ),
          child: Row(children: [
            Expanded(child: Text(value, maxLines: 1, style: ts(12, weight: 600))),
            const AppIcon(Ico.chevronDown, size: 16),
          ]),
        ),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.onTap});

  final String title;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 9),
        child: Row(children: [
          Expanded(child: Text(title, style: ts(16, weight: 700))),
          if (trailing != null)
            InkWell(
              onTap: onTap,
              child: Text(trailing!, style: ts(11, weight: 600, color: onTap == null ? C.muted : C.text)),
            ),
        ]),
      );
}

class StatCard extends StatelessWidget {
  const StatCard(this.label, this.value, this.note, {super.key, this.noteColor = C.muted});

  final String label;
  final String value;
  final String note;
  final Color noteColor;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, color: C.muted, weight: 600)),
          const SizedBox(height: 3),
          Text(value, style: ts(25, weight: 700)),
          const SizedBox(height: 3),
          Text(note, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(11, color: noteColor, weight: 600)),
        ]),
      );
}

class CardPair extends StatelessWidget {
  const CardPair(this.left, this.right, {super.key});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ]);
}

class ProgressLine extends StatelessWidget {
  const ProgressLine(this.value, {super.key, this.color = C.green});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(value: value, minHeight: 7, color: color, backgroundColor: C.track),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = C.green, this.background = Colors.black, this.dot = true});

  final String text;
  final Color color;
  final Color background;
  final bool dot;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (dot) ...[CircleAvatar(radius: 3, backgroundColor: color), const SizedBox(width: 6)],
          Text(text, style: ts(11, color: color, weight: 700)),
        ]),
      );
}

/// Строка списка: значок, заголовок с подписью и что-то справа.
class ListRow extends StatelessWidget {
  const ListRow({super.key, this.leading, required this.title, this.subtitle, this.trailing, this.onTap});

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(children: [
            if (leading != null) SizedBox(width: 30, child: Align(alignment: Alignment.centerLeft, child: leading)),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: ts(13, weight: 700)),
                if (subtitle != null) Text(subtitle!, style: ts(11, color: C.muted)),
              ]),
            ),
            if (trailing != null) Padding(padding: const EdgeInsets.only(left: 8), child: trailing),
          ]),
        ),
      );
}

class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.rows, this.indent = 43});

  final List<Widget> rows;
  final double indent;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: C.border, indent: indent, endIndent: 13),
            rows[i],
          ],
        ]),
      );
}

/// Нижняя панель со списком «заголовок — подпись».
void showList(BuildContext context, String title, List<(String, String)> items) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(13, 0, 13, 8), child: Text(title, style: ts(17, weight: 700))),
          for (final (head, sub) in items) ListRow(title: head, subtitle: sub),
          const SizedBox(height: 12),
        ]),
      ),
    ),
  );
}
