import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/depo.dart';
import 'data/kayit_deposu.dart';
import 'sources/tcmb.dart';
import 'state/kur_denetleyici.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final kayitlar = KayitDeposu(DosyaDepo());
  final kurlar = KurDenetleyici(kayitlar: kayitlar, kaynak: TcmbKaynagi());
  runApp(AjansFinansApp(kurlar: kurlar));
  // Önce kayıtlı bülten ekrana gelir, sonra yenisi indirilir.
  unawaited(kurlar.yukle().then((_) => kurlar.yenile()));
}
