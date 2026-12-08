import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/depo.dart';
import 'data/kayit_deposu.dart';
import 'data/yedek_dosyalari.dart';
import 'sources/duyuru_besleme.dart';
import 'sources/tcmb.dart';
import 'state/bulten_denetleyici.dart';
import 'state/duyuru_denetleyici.dart';
import 'state/kur_denetleyici.dart';
import 'state/takip_denetleyici.dart';
import 'state/yedek_denetleyici.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final kayitlar = KayitDeposu(DosyaDepo());
  final kurlar = KurDenetleyici(kayitlar: kayitlar, kaynak: TcmbKaynagi());
  final takip = TakipDenetleyici(kayitlar: kayitlar);
  final duyurular = DuyuruDenetleyici(
    kayitlar: kayitlar,
    besleme: DuyuruBeslemesi(),
  );
  final bulten = BultenDenetleyici(kayitlar: kayitlar);
  final yedek = YedekDenetleyici(
    kayitlar: kayitlar,
    dosyalar: AndroidYedekDosyalari(),
    oncekiKopya: DosyaDepo(ad: 'geri_yukleme_oncesi.json'),
    // Geri yüklemeden sonra ekranlar yeni veriyi okur; kurlar ve duyurular
    // internetten yeniden denenir.
    yenile: () async {
      await Future.wait([
        takip.yukle(),
        bulten.yukle(),
        kurlar.yukle(),
        duyurular.yukle(),
      ]);
      unawaited(kurlar.yenile());
      unawaited(duyurular.yenile());
    },
  );
  runApp(
    AjansFinansApp(
      kurlar: kurlar,
      takip: takip,
      duyurular: duyurular,
      bulten: bulten,
      yedek: yedek,
    ),
  );
  unawaited(takip.yukle());
  unawaited(bulten.yukle());
  unawaited(yedek.yukle());
  // Önce kayıtlı bülten ekrana gelir, sonra yenisi indirilir.
  unawaited(kurlar.yukle().then((_) => kurlar.yenile()));
  unawaited(duyurular.yukle().then((_) => duyurular.yenile()));
}
