import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/depo.dart';
import 'data/kayit_deposu.dart';
import 'sources/duyuru_besleme.dart';
import 'sources/tcmb.dart';
import 'state/duyuru_denetleyici.dart';
import 'state/kur_denetleyici.dart';
import 'state/takip_denetleyici.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final kayitlar = KayitDeposu(DosyaDepo());
  final kurlar = KurDenetleyici(kayitlar: kayitlar, kaynak: TcmbKaynagi());
  final takip = TakipDenetleyici(kayitlar: kayitlar);
  final duyurular = DuyuruDenetleyici(
    kayitlar: kayitlar,
    besleme: DuyuruBeslemesi(),
  );
  runApp(
    AjansFinansApp(kurlar: kurlar, takip: takip, duyurular: duyurular),
  );
  unawaited(takip.yukle());
  // Önce kayıtlı bülten ekrana gelir, sonra yenisi indirilir.
  unawaited(kurlar.yukle().then((_) => kurlar.yenile()));
  unawaited(duyurular.yukle().then((_) => duyurular.yenile()));
}
