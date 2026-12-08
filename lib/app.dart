import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'state/bulten_denetleyici.dart';
import 'state/duyuru_denetleyici.dart';
import 'state/kur_denetleyici.dart';
import 'state/takip_denetleyici.dart';
import 'state/yedek_denetleyici.dart';
import 'ui/screens/home_shell.dart';
import 'ui/theme.dart';

class AjansFinansApp extends StatelessWidget {
  const AjansFinansApp({
    super.key,
    required this.kurlar,
    required this.takip,
    required this.duyurular,
    required this.bulten,
    required this.yedek,
    this.now,
  });

  final KurDenetleyici kurlar;
  final TakipDenetleyici takip;
  final DuyuruDenetleyici duyurular;
  final BultenDenetleyici bulten;
  final YedekDenetleyici yedek;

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
      home: HomeShell(
        kurlar: kurlar,
        takip: takip,
        duyurular: duyurular,
        bulten: bulten,
        yedek: yedek,
        now: now,
      ),
    );
  }
}
