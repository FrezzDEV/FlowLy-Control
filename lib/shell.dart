import 'dart:async';

import 'package:flutter/material.dart';

import 'format.dart';
import 'icons.dart';
import 'screens/events.dart';
import 'screens/finance.dart';
import 'screens/keep_alive.dart';
import 'screens/overview.dart';
import 'screens/servers.dart';
import 'screens/settings.dart';
import 'screens/users.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class Shell extends StatefulWidget {
  const Shell({super.key, required this.store});

  final AppStore store;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  static const _tabs = [
    (Ico.grid, 'Обзор'),
    (Ico.users, 'Люди'),
    (Ico.server, 'Серверы'),
    (Ico.alert, 'События'),
    (Ico.wallet, 'Финансы'),
  ];

  int _tab = 0;
  bool _showKeepAlive = false;
  String _seen = '';

  AppStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(store.init());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(store.refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.dispose();
    super.dispose();
  }

  String get _signature => store.incidents.map((i) => i.title).join('|');

  void _bell() {
    setState(() => _seen = _signature);
    showList(context, 'Уведомления', [
      if (store.incidents.isEmpty) ('Проблем не найдено', 'По доступным данным'),
      for (final i in store.incidents) (i.title, '${when(i.at)} · ${i.detail}'),
    ]);
  }

  void _settings() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SettingsScreen(store: store)));

  void _open(int tab) => setState(() {
        _tab = tab;
        _showKeepAlive = false;
      });

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _tab == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (_showKeepAlive && _tab == 2) {
            setState(() => _showKeepAlive = false);
          } else {
            _open(0);
          }
        },
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListenableBuilder(
              listenable: store,
              builder: (context, _) {
                final frame = Frame(
                  store: store,
                  onBell: _bell,
                  onSettings: _settings,
                  unread: store.incidents.isNotEmpty && _signature != _seen,
                );
                // IndexedStack сохраняет фильтры и прокрутку при переключении вкладок.
                return IndexedStack(index: _tab, children: [
                  OverviewScreen(frame: frame, onInfrastructure: () => _open(2)),
                  UsersScreen(frame: frame),
                  _showKeepAlive
                      ? KeepAliveScreen(frame: frame, onBack: () => setState(() => _showKeepAlive = false))
                      : ServersScreen(frame: frame, onKeepAlive: () => setState(() => _showKeepAlive = true)),
                  EventsScreen(frame: frame),
                  FinanceScreen(frame: frame),
                ]);
              },
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(color: C.nav, border: Border(top: BorderSide(color: C.border))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  for (var i = 0; i < _tabs.length; i++)
                    Expanded(
                      child: InkResponse(
                        key: Key('tab$i'),
                        onTap: () => _open(i),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            width: 52,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i == _tab ? C.selected : null,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: AppIcon(_tabs[i].$1, color: i == _tab ? C.text : C.faint),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _tabs[i].$2,
                            maxLines: 1,
                            style: ts(10, color: i == _tab ? C.text : C.faint, weight: i == _tab ? 700 : 500),
                          ),
                        ]),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      );
}
