import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ui/screens/home_shell.dart';
import 'ui/theme.dart';

class AjansFinansApp extends StatelessWidget {
  const AjansFinansApp({super.key, this.now});

  /// Testlerde ekranda görünen tarih sabitlenebilir.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ajans Finans',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeShell(now: now),
    );
  }
}
