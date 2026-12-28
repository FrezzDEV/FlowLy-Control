import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shell.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadAppFont();
  runApp(FlowLyAdminApp(store: AppStore()));
}

class FlowLyAdminApp extends StatelessWidget {
  const FlowLyAdminApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'FlowLy Admin',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        home: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: C.nav,
          ),
          child: Shell(store: store),
        ),
      );
}
