import 'dart:async';

import 'package:flutter/material.dart';

import 'data.dart';
import 'icons.dart';
import 'screens/events.dart';
import 'screens/finance.dart';
import 'screens/keep_alive.dart';
import 'screens/overview.dart';
import 'screens/servers.dart';
import 'screens/users.dart';
import 'theme.dart';
import 'widgets.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _tabs = [
    (Ico.grid, 'Обзор'),
    (Ico.users, 'Люди'),
    (Ico.server, 'Серверы'),
    (Ico.alert, 'События'),
    (Ico.wallet, 'Финансы'),
  ];

  final _keepAlive = KeepAliveModel();
  late final Timer _timer;
  int _tab = 0;
  bool _showKeepAlive = false;
  bool _unread = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _keepAlive.tick());
  }

  @override
  void dispose() {
    _timer.cancel();
    _keepAlive.dispose();
    super.dispose();
  }

  void _bell() {
    setState(() => _unread = false);
    showList(context, 'Уведомления', [for (final i in incidents.where((i) => i.open)) (i.title, '${i.time} · ${i.detail}')]);
  }

  void _open(int tab) => setState(() {
        _tab = tab;
        _showKeepAlive = false;
      });

  @override
  Widget build(BuildContext context) {
    // IndexedStack сохраняет фильтры и прокрутку при переключении вкладок.
    final pages = [
      OverviewScreen(onBell: _bell, unread: _unread, onInfrastructure: () => _open(2)),
      UsersScreen(onBell: _bell, unread: _unread),
      _showKeepAlive
          ? KeepAliveScreen(
              model: _keepAlive,
              onBell: _bell,
              unread: _unread,
              onBack: () => setState(() => _showKeepAlive = false),
            )
          : ServersScreen(onBell: _bell, unread: _unread, onKeepAlive: () => setState(() => _showKeepAlive = true)),
      EventsScreen(onBell: _bell, unread: _unread),
      FinanceScreen(onBell: _bell, unread: _unread),
    ];

    return PopScope(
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
        body: SafeArea(bottom: false, child: IndexedStack(index: _tab, children: pages)),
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
}
