import 'dart:async';

import 'package:flutter/material.dart';

import '../icons.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final _render = TextEditingController(text: widget.store.renderKey);
  late final _token = TextEditingController(text: widget.store.adminToken);
  late final _url = TextEditingController(text: widget.store.serverUrl);

  @override
  void dispose() {
    _render.dispose();
    _token.dispose();
    _url.dispose();
    super.dispose();
  }

  Widget _field(String key, String label, String help, TextEditingController c, {bool secret = true}) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextField(
          key: Key(key),
          controller: c,
          obscureText: secret,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(labelText: label, helperText: help, helperMaxLines: 4, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Подключение', style: ts(18, weight: 700)), backgroundColor: C.bg),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          _field('renderKey', 'API-ключ Render',
              'Render → Account Settings → API Keys. Ключ даёт полный доступ к аккаунту; приложение только читает.', _render),
          _field('adminToken', 'Токен администратора FlowLy', 'Значение ADMIN_TOKEN на сервере.', _token),
          _field('serverUrl', 'Адрес сервера (необязательно)',
              'Пусто — берётся из выбранного сервиса Render.', _url, secret: false),
          FilledButton(
            onPressed: () {
              unawaited(widget.store.save(render: _render.text, token: _token.text, url: _url.text));
              Navigator.pop(context);
            },
            child: const Text('Сохранить'),
          ),
          const SizedBox(height: 18),
          ListenableBuilder(
            listenable: widget.store,
            builder: (context, _) => widget.store.services.isEmpty
                ? const SizedBox.shrink()
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SectionHeader('Сервис Render'),
                    ListCard(rows: [
                      for (final s in widget.store.services)
                        ListRow(
                          onTap: () => unawaited(widget.store.selectService(s.id)),
                          leading: const AppIcon(Ico.server),
                          title: s.name,
                          subtitle: s.url,
                          trailing: s.id == widget.store.serviceId ? const AppIcon(Ico.check, color: C.green) : null,
                        ),
                    ]),
                  ]),
          ),
        ]),
      );
}
