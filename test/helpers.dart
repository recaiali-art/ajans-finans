import 'dart:io';

import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/data/yedek_dosyalari.dart';
import 'package:ajans_finans/domain/bulten.dart';
import 'package:ajans_finans/domain/duyuru.dart';
import 'package:ajans_finans/domain/kur.dart';
import 'package:ajans_finans/sources/duyuru_besleme.dart';
import 'package:ajans_finans/state/bulten_denetleyici.dart';
import 'package:ajans_finans/state/duyuru_denetleyici.dart';
import 'package:ajans_finans/sources/tcmb.dart';
import 'package:ajans_finans/domain/kayit.dart';
import 'package:ajans_finans/state/kur_denetleyici.dart';
import 'package:ajans_finans/state/takip_denetleyici.dart';
import 'package:ajans_finans/state/yedek_denetleyici.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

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

/// Hiç duyurusu olmayan denetleyici. Ağa çıkmaz (yenile çağrılmaz).
DuyuruDenetleyici bosDuyurular() => DuyuruDenetleyici(
  kayitlar: KayitDeposu(BellekDepo()),
  besleme: DuyuruBeslemesi(),
);

/// Örnek TCMB, FED ve ECB beslemeleriyle dolu denetleyici; hepsi
/// 07.12.2026 12:35 (İstanbul) kontrol edilmiş.
DuyuruDenetleyici doluDuyurular() {
  final d = bosDuyurular();
  final alindi = DateTime.utc(2026, 12, 7, 9, 35);
  d.duyurular = duyurulariBirlestir(const [], {
    for (final (k, dosya) in [
      (DuyuruKaynagi.tcmb, 'tcmb_basin.xml'),
      (DuyuruKaynagi.fed, 'fed_monetary.xml'),
      (DuyuruKaynagi.ecb, 'ecb_press.xml'),
    ])
      k: beslemeOku(
        File('test/fixtures/$dosya').readAsStringSync(),
        k,
        alindi: alindi,
      ),
  });
  return d;
}

/// Boş bülten arşivi; saat Pazartesi 7 Aralık 2026, 12:40 (İstanbul).
BultenDenetleyici bosBulten() => BultenDenetleyici(
  kayitlar: KayitDeposu(BellekDepo()),
  saat: () => DateTime.utc(2026, 12, 7, 9, 40),
);

/// İki günü kayıtlı arşiv: 4 Aralık (kurlu, notlu) ve 2 Aralık (kursuz).
Future<BultenDenetleyici> doluBulten() async {
  final b = bosBulten();
  final kurlar = doluKurlar().bulten;
  final duyurular = doluDuyurular().duyurular;
  await b.kayitlar.degistir(
    (k) => k
        .bulteniKaydet(
          bultenHazirla(
            simdi: DateTime.utc(2026, 12, 4, 15, 5),
            kurBulteni: kurlar,
            duyurular: duyurular,
            not: 'Faiz kararı perşembe. Euro tarafını izle.',
          ),
        )
        .bulteniKaydet(
          bultenHazirla(
            simdi: DateTime.utc(2026, 12, 2, 5, 30),
            kurBulteni: null,
            duyurular: duyurular,
            not: '',
          ),
        ),
  );
  return b;
}

/// Bugünün gündemi ekranının kaydırılan listesi (not alanının kendi
/// kaydırıcısıyla karışmasın diye).
Finder bultenKaydirici() => find
    .descendant(
      of: find.byKey(const ValueKey('bulten-liste')),
      matching: find.byType(Scrollable),
    )
    .first;

/// Android pencerelerinin yerine geçen sahte dosya kapısı.
class SahteYedekDosyalari implements YedekDosyalari {
  /// Kişi "Kaydet" penceresinde vazgeçerse false.
  bool kaydetsin = true;

  /// Dosya seçme penceresinde seçilen dosyanın metni (null: vazgeçti).
  String? acilacak;
  String? kaydedilenAd;
  String? kaydedilenMetin;

  @override
  Future<bool> kaydet(String ad, String metin) async {
    if (!kaydetsin) return false;
    kaydedilenAd = ad;
    kaydedilenMetin = metin;
    return true;
  }

  @override
  Future<String?> ac() async => acilacak;
}

/// Yedek denetleyicisi; saat Salı 8 Aralık 2026, 14:10 (İstanbul).
YedekDenetleyici bosYedek({
  KayitDeposu? kayitlar,
  SahteYedekDosyalari? dosyalar,
  BellekDepo? kopya,
  Future<void> Function()? yenile,
}) => YedekDenetleyici(
  kayitlar: kayitlar ?? KayitDeposu(BellekDepo()),
  dosyalar: dosyalar ?? SahteYedekDosyalari(),
  oncekiKopya: kopya ?? BellekDepo(),
  yenile: yenile ?? () async {},
  saat: () => DateTime.utc(2026, 12, 8, 11, 10),
);
