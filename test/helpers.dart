import 'dart:io';

import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/domain/kur.dart';
import 'package:ajans_finans/sources/tcmb.dart';
import 'package:ajans_finans/domain/kayit.dart';
import 'package:ajans_finans/state/kur_denetleyici.dart';
import 'package:ajans_finans/state/takip_denetleyici.dart';
import 'package:flutter/services.dart';

/// Gerçek yazı tiplerini yükler. Yüklenmezse test yazı tipi her harfi geniş
/// bir kare çizer ve satırlar yanlışlıkla taşar.
Future<void> loadFonts() async {
  final inter = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await inter.load();
  final tight = FontLoader('InterTight');
  for (final w in ['Medium', 'SemiBold', 'Bold']) {
    tight.addFont(rootBundle.load('assets/fonts/InterTight-$w.ttf'));
  }
  await tight.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final f = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (f.existsSync()) {
      final icons = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      await icons.load();
    }
  }
}

/// Hiç bülteni olmayan kur denetleyicisi. Ağa çıkmaz.
KurDenetleyici bosKurlar() =>
    KurDenetleyici(kayitlar: KayitDeposu(BellekDepo()), kaynak: TcmbKaynagi());

/// Örnek TCMB dosyasıyla (04.12.2026; CHF yok) dolu kur denetleyicisi.
KurDenetleyici doluKurlar() {
  final k = bosKurlar();
  k.bulten = tcmbBulteniOku(
    File('test/fixtures/tcmb_today.xml').readAsStringSync(),
    alindi: DateTime(2026, 12, 4, 16),
  );
  return k;
}

/// Boş takip listesi. Bellekte durur.
TakipDenetleyici bosTakip() => TakipDenetleyici(
  kayitlar: KayitDeposu(BellekDepo()),
  saat: () => DateTime(2026, 12, 7, 8),
);

/// İki kur ve iki kendi kalemi olan takip listesi (tuvaldeki örnekler).
Future<TakipDenetleyici> doluTakip() async {
  final t = bosTakip();
  await t.kurEkle('USD', not: "Kira ödemesi ayın 5'inde");
  await t.kurEkle('EUR', not: 'Tatil bütçesi');
  await t.serbestEkle(
    ad: 'Konut kredisi faizi',
    not: 'Bankanın sayfasından bakıyorum',
    baglanti: 'https://example.com',
  );
  await t.serbestEkle(
    ad: 'Enflasyon (TÜİK)',
    not: "Her ayın 3'ünde açıklanıyor",
  );
  return t;
}

/// Kayıt dosyasındaki takip listesi (yazmanın gerçekten yapıldığını görmek için).
List<TakipKalemi> kayitliListe(TakipDenetleyici t) =>
    t.kayitlar.kayitlar.takipListesi;
