import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadAppFont();
  runApp(const FlowLyAdminApp());
}

class FlowLyAdminApp extends StatelessWidget {
  const FlowLyAdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'FlowLy Admin',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        home: const AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: C.nav,
          ),
          child: Shell(),
        ),
      );
}
