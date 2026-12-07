import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/depo.dart';
import 'data/kayit_deposu.dart';
import 'sources/tcmb.dart';
import 'state/kur_denetleyici.dart';
import 'state/takip_denetleyici.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final kayitlar = KayitDeposu(DosyaDepo());
  final kurlar = KurDenetleyici(kayitlar: kayitlar, kaynak: TcmbKaynagi());
  final takip = TakipDenetleyici(kayitlar: kayitlar);
  runApp(AjansFinansApp(kurlar: kurlar, takip: takip));
  unawaited(takip.yukle());
  // Önce kayıtlı bülten ekrana gelir, sonra yenisi indirilir.
  unawaited(kurlar.yukle().then((_) => kurlar.yenile()));
}
