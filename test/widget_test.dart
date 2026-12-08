import 'package:ajans_finans/app.dart';
import 'package:ajans_finans/domain/duyuru.dart';
import 'package:ajans_finans/sources/kaynak_hatasi.dart';
import 'package:ajans_finans/state/bulten_denetleyici.dart';
import 'package:ajans_finans/state/duyuru_denetleyici.dart';
import 'package:ajans_finans/state/kur_denetleyici.dart';
import 'package:ajans_finans/state/takip_denetleyici.dart';
import 'package:ajans_finans/state/yedek_denetleyici.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> open(
    WidgetTester t, {
    Size size = const Size(390, 844),
    KurDenetleyici? kurlar,
    TakipDenetleyici? takip,
    DuyuruDenetleyici? duyurular,
    BultenDenetleyici? bulten,
    YedekDenetleyici? yedek,
    DateTime? now,
  }) async {
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      AjansFinansApp(
        kurlar: kurlar ?? bosKurlar(),
        takip: takip ?? bosTakip(),
        duyurular: duyurular ?? bosDuyurular(),
        bulten: bulten ?? bosBulten(),
        yedek: yedek ?? bosYedek(),
        now: now ?? DateTime(2026, 12, 7, 8),
      ),
    );
    await t.pumpAndSettle();
  }

  /// Özet'teki "Tümü" ile takip listesini açar. Düğme alt menünün altında
  /// kalmasın diye önce ekranın üstüne kaydırılır.
  Future<void> takipAc(WidgetTester t) async {
    final tumu = find.byKey(const ValueKey('takip-tumu'));
    await t.scrollUntilVisible(tumu, 200);
    await t.ensureVisible(tumu);
    await t.pumpAndSettle();
    await t.tap(tumu);
    await t.pumpAndSettle();
  }

  testWidgets('Özet açılır, tarih ve bölümler görünür', (t) async {
    await open(t);
    expect(find.text('Piyasa özeti'), findsOneWidget);
    expect(find.text('7 Aralık Pazartesi · İstanbul'), findsOneWidget);
    expect(find.text('Döviz kurları'), findsOneWidget);
    expect(find.text('Henüz duyuru yok'), findsOneWidget);
    expect(find.text('Takip listem'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Bugünün gündemi'), 200);
    expect(find.text('Bugünün gündemi'), findsOneWidget);
  });

  testWidgets('Özette sahte sayı gösterilmez', (t) async {
    await open(t);
    // Rakam içeren metinler yalnız tarih satırı ve boş takip listesi
    // açıklamasıdır ("en üstteki 3 kalem").
    final rakamli = find.byWidgetPredicate(
      (w) => w is Text && RegExp(r'\d').hasMatch(w.data ?? ''),
    );
    expect(rakamli, findsNWidgets(2));
    expect(find.textContaining('Takip listene ekle'), findsOneWidget);
  });

  testWidgets('alt menüdeki her sekme açılır', (t) async {
    await open(t);
    const aciklama = {
      'Piyasalar': 'Kurlar ve piyasa tabloları burada olacak.',
      'Haberler':
          "Merkez bankası duyuruları şimdilik Özet'teki Duyurular kartında.",
      'Arşiv': 'Arşivin henüz boş',
      'Daha': 'Yedeği dışa aktar',
    };
    for (final e in aciklama.entries) {
      await t.tap(find.byKey(ValueKey('nav-${e.key}')));
      await t.pumpAndSettle();
      expect(find.text(e.value), findsOneWidget, reason: e.key);
    }
    await t.tap(find.byKey(const ValueKey('nav-Özet')));
    await t.pumpAndSettle();
    expect(find.text('Piyasa özeti'), findsOneWidget);
  });

  testWidgets('küçük ekranda ve büyük yazıda taşma olmaz', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(t, size: const Size(320, 640));
    for (final ad in ['Piyasalar', 'Haberler', 'Arşiv', 'Daha', 'Özet']) {
      await t.tap(find.byKey(ValueKey('nav-$ad')));
      await t.pumpAndSettle();
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('kur yoksa sıfır değil açıklama görünür', (t) async {
    await open(t);
    expect(
      find.text('Henüz kur alınmadı. Yenilemek için ekranı aşağı çek.'),
      findsOneWidget,
    );
  });

  testWidgets('dört kur kutusu TCMB satışı ve bülten tarihiyle görünür', (
    t,
  ) async {
    await open(t, kurlar: doluKurlar());
    for (final kod in ['USD', 'EUR', 'GBP', 'CHF']) {
      expect(find.byKey(ValueKey('kur-$kod')), findsOneWidget, reason: kod);
    }
    expect(find.text('TCMB satış · bülten 04.12'), findsOneWidget);
    expect(find.text('USD · güncel'), findsOneWidget);
    expect(find.text('44,2029'), findsOneWidget);
    expect(find.text('Alış 44,1234 · TCMB 04.12'), findsOneWidget);
    // Örnek dosyada CHF yok: sıfır değil tire yazılır.
    expect(find.text('CHF · veri yok'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('0,0000'), findsNothing);
  });

  testWidgets('bülten gecikince ve eskiyince durum değişir', (t) async {
    // Pazartesi 16:00: bugünün bülteni bekleniyor.
    await open(t, kurlar: doluKurlar(), now: DateTime(2026, 12, 7, 16));
    expect(find.text('USD · bugünkü bekleniyor'), findsOneWidget);
    // Bir hafta sonra: eski bülten.
    await open(t, kurlar: doluKurlar(), now: DateTime(2026, 12, 11, 16));
    expect(find.text('USD · eski bülten'), findsOneWidget);
  });

  testWidgets('kur kutuları küçük ekranda ve büyük yazıda taşmaz', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(t, size: const Size(320, 640), kurlar: doluKurlar());
    expect(find.byKey(const ValueKey('kur-USD')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Özet takip listesinin ilk 3 kalemini gösterir', (t) async {
    await open(t, kurlar: doluKurlar(), takip: await doluTakip());
    await t.scrollUntilVisible(find.byKey(const ValueKey('takip-tumu')), 200);
    expect(find.text('Tümü (4)'), findsOneWidget);
    expect(find.text('Tatil bütçesi'), findsOneWidget);
    expect(find.text('Konut kredisi faizi'), findsOneWidget);
    // Dördüncü kalem yalnız listede görünür.
    expect(find.text('Enflasyon (TÜİK)'), findsNothing);
    // Kur kaleminde TCMB satış ve bülten günü yazar.
    expect(find.text('TCMB 04.12'), findsNWidgets(2));
  });

  testWidgets(
    'takip listesi açılır; kur fiyatı ve kaynak yazar, alt menü durur',
    (t) async {
      await open(t, kurlar: doluKurlar(), takip: await doluTakip());
      await takipAc(t);
      expect(find.text('Kalemlerin'), findsOneWidget);
      expect(find.text('4 kalem · kurlar TCMB 04.12'), findsOneWidget);
      expect(find.text('USD · Amerikan doları'), findsOneWidget);
      expect(find.text('Enflasyon (TÜİK)'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('baglanti-Konut kredisi faizi')),
        findsOneWidget,
      );
      // Alt menüden başka sekmeye geçilince liste kapanır.
      await t.tap(find.byKey(const ValueKey('nav-Arşiv')).last);
      await t.pumpAndSettle();
      expect(find.text('Arşivin henüz boş'), findsOneWidget);
    },
  );

  testWidgets('kur eklenir, aynı kur ikinci kez seçilemez', (t) async {
    final takip = bosTakip();
    await open(t, kurlar: doluKurlar(), takip: takip);
    await t.scrollUntilVisible(find.byKey(const ValueKey('bos-ekle')), 200);
    await t.tap(find.byKey(const ValueKey('bos-ekle')));
    await t.pumpAndSettle();
    // Kur seçilmeden eklenmez.
    await t.tap(find.byKey(const ValueKey('ekle-onay')));
    await t.pumpAndSettle();
    expect(find.text('Bir kur seç.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('kur-sec-GBP')));
    await t.enterText(find.byKey(const ValueKey('alan-not')), 'Okul taksidi');
    await t.tap(find.byKey(const ValueKey('ekle-onay')));
    await t.pumpAndSettle();
    expect(kayitliListe(takip).single.kurKodu, 'GBP');
    expect(find.text('Okul taksidi'), findsOneWidget);
    // Yeniden açınca GBP seçeneklerde yok.
    await t.tap(find.byKey(const ValueKey('takip-tumu')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('takip-ekle')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('kur-sec-GBP')), findsNothing);
    expect(find.byKey(const ValueKey('kur-sec-USD')), findsOneWidget);
  });

  testWidgets('kendi kalemi eklenir; bozuk bağlantı kabul edilmez', (t) async {
    final takip = bosTakip();
    await open(t, takip: takip);
    await t.scrollUntilVisible(find.byKey(const ValueKey('bos-ekle')), 200);
    await t.tap(find.byKey(const ValueKey('bos-ekle')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('tur-serbest')));
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(const ValueKey('alan-ad')),
      'Kira artış oranı',
    );
    await t.enterText(find.byKey(const ValueKey('alan-baglanti')), 'tuik');
    await t.tap(find.byKey(const ValueKey('ekle-onay')));
    await t.pumpAndSettle();
    expect(
      find.text('Bağlantı http:// ya da https:// ile başlamalı.'),
      findsOneWidget,
    );
    await t.enterText(
      find.byKey(const ValueKey('alan-baglanti')),
      'https://data.tuik.gov.tr',
    );
    await t.tap(find.byKey(const ValueKey('ekle-onay')));
    await t.pumpAndSettle();
    final k = kayitliListe(takip).single;
    expect(k.ad, 'Kira artış oranı');
    expect(k.kurKodu, isNull);
    expect(k.baglanti, 'https://data.tuik.gov.tr');
  });

  testWidgets('düzenlemede silinir, Geri al ile yerine döner', (t) async {
    final takip = await doluTakip();
    await open(t, kurlar: doluKurlar(), takip: takip);
    await takipAc(t);
    await t.tap(find.byKey(const ValueKey('duzenle')));
    await t.pumpAndSettle();
    expect(find.text('Bitti'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('sil-EUR · Euro')));
    await t.pumpAndSettle();
    expect(kayitliListe(takip).map((k) => k.kurKodu ?? k.ad), [
      'USD',
      'Konut kredisi faizi',
      'Enflasyon (TÜİK)',
    ]);
    expect(find.text('EUR listeden çıkarıldı'), findsOneWidget);
    await t.tap(find.text('Geri al'));
    await t.pumpAndSettle();
    expect(kayitliListe(takip)[1].kurKodu, 'EUR');
  });

  testWidgets('takip listesi küçük ekranda ve büyük yazıda taşmaz', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      t,
      size: const Size(320, 640),
      kurlar: doluKurlar(),
      takip: await doluTakip(),
    );
    await takipAc(t);
    await t.tap(find.byKey(const ValueKey('duzenle')));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('takip-ekle')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await t.tap(find.byKey(const ValueKey('takip-ekle')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('tur-serbest')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  /// Özet'teki duyurular kartının "Tümü" düğmesiyle duyurular ekranını açar.
  Future<void> duyurularAc(WidgetTester t) async {
    final tumu = find.byKey(const ValueKey('duyuru-tumu'));
    await t.scrollUntilVisible(tumu, 200);
    await t.ensureVisible(tumu);
    await t.pumpAndSettle();
    await t.tap(tumu);
    await t.pumpAndSettle();
  }

  testWidgets('Özet en yeni 3 duyuruyu kaynak ve zamanıyla gösterir', (
    t,
  ) async {
    await open(t, duyurular: doluDuyurular());
    expect(find.text('Duyurular'), findsOneWidget);
    expect(find.text('TCMB · FED · ECB · kontrol 07.12 12:35'), findsOneWidget);
    expect(find.textContaining('Philip R. Lane'), findsOneWidget);
    expect(find.text('ECB basın · 04.12 16:00'), findsOneWidget);
    expect(find.text('ECB basın · 04.12 11:15'), findsOneWidget);
    expect(find.text('TCMB basın duyuruları · 26.11 18:27'), findsOneWidget);
    // Dördüncü ve sonrası Özet'te yok.
    expect(find.textContaining('Makroihtiyati'), findsNothing);
  });

  testWidgets('Tümü ile duyurular açılır, kaynağa göre süzülür', (t) async {
    await open(t, duyurular: doluDuyurular());
    await duyurularAc(t);
    expect(
      find.text('Son kontrol 07.12 12:35 · 3 resmi kaynak'),
      findsOneWidget,
    );
    expect(find.text('Son duyurular'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('suzgec-FED')));
    await t.pumpAndSettle();
    expect(find.text('FED para politikası'), findsOneWidget);
    expect(find.textContaining('Philip R. Lane'), findsNothing);
    expect(
      find.text('FED para politikası · 24.11 22:00 · İngilizce'),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('suzgec-TCMB')));
    await t.pumpAndSettle();
    expect(find.textContaining('Makroihtiyati'), findsOneWidget);
    expect(find.text('TCMB basın duyuruları · 26.11'), findsOneWidget);
  });

  testWidgets('kaynağa ulaşılamazsa eski kayıt tarihiyle durur', (t) async {
    final d = doluDuyurular()..hatalar = {DuyuruKaynagi.fed: HataTuru.baglanti};
    await open(t, duyurular: d);
    expect(find.text("FED'e şu an ulaşılamadı"), findsOneWidget);
    expect(find.text('Listede 07.12 12:35 kaydı duruyor'), findsOneWidget);
    d.hatalar = {for (final k in DuyuruKaynagi.values) k: HataTuru.baglanti};
    d.notifyListeners();
    await t.pumpAndSettle();
    expect(find.text('Çevrimdışı · son kayıt gösteriliyor'), findsOneWidget);
    expect(find.text('Son başarılı kontrol 07.12 12:35'), findsOneWidget);
  });

  testWidgets('duyurular küçük ekranda ve büyük yazıda taşmaz', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final d = doluDuyurular()..hatalar = {DuyuruKaynagi.fed: HataTuru.baglanti};
    await open(t, size: const Size(320, 640), duyurular: d);
    await duyurularAc(t);
    expect(t.takeException(), isNull);
  });

  /// Özet'teki koyu karttan Bugünün gündemi ekranını açar.
  Future<void> bultenAc(WidgetTester t) async {
    final kart = find.byKey(const ValueKey('bulten-ac'));
    await t.scrollUntilVisible(kart, 200);
    await t.tap(kart);
    await t.pumpAndSettle();
  }

  Future<void> kaydet(WidgetTester t) async {
    final dugme = find.byKey(const ValueKey('bulten-kaydet'));
    await t.scrollUntilVisible(dugme, 200, scrollable: bultenKaydirici());
    await t.tap(dugme);
    await t.pumpAndSettle();
  }

  testWidgets('bugünün gündemi kaydedilir; aynı gün ikinci kayıt güncellenir', (
    t,
  ) async {
    final bulten = bosBulten();
    await open(
      t,
      kurlar: doluKurlar(),
      duyurular: doluDuyurular(),
      bulten: bulten,
    );
    await t.scrollUntilVisible(find.byKey(const ValueKey('bulten-ac')), 200);
    expect(find.text('Henüz kaydedilmedi'), findsOneWidget);
    await bultenAc(t);
    expect(find.text('7 Aralık 2026, Pazartesi · İstanbul'), findsOneWidget);
    expect(find.text('Bugün henüz kaydedilmedi'), findsOneWidget);
    expect(find.text('Arşivin henüz boş'), findsOneWidget);
    expect(
      find.text('TCMB gösterge kurları · bülten 04.12 · alındı 04.12 19:00'),
      findsOneWidget,
    );
    await t.enterText(
      find.byKey(const ValueKey('gunun-notu')),
      'Euro tarafını izle',
    );
    await kaydet(t);
    expect(find.text("Bugünün gündemi Arşiv'e kaydedildi."), findsOneWidget);
    expect(bulten.arsiv, hasLength(1));
    final kayit = bulten.arsiv.single;
    expect(kayit.not, 'Euro tarafını izle');
    expect(kayit.kurBulteni!.kurlar.map((k) => k.kod), ['USD', 'EUR', 'GBP']);
    expect(kayit.duyurular, isNotEmpty);
    await t.scrollUntilVisible(
      find.text("Arşiv'e kaydedildi"),
      -200,
      scrollable: bultenKaydirici(),
    );
    expect(
      find.text('Kayıt 07.12 12:40 · yeniden kaydedersen güncellenir'),
      findsOneWidget,
    );
    // İkinci kayıt yeni gün açmaz, notu günceller.
    await t.enterText(find.byKey(const ValueKey('gunun-notu')), 'Güncel not');
    await kaydet(t);
    expect(find.text('Kaydı güncelle'), findsOneWidget);
    expect(bulten.arsiv, hasLength(1));
    expect(bulten.arsiv.single.not, 'Güncel not');
    // Özet'teki kart kaydı gösterir.
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('geri')),
      -200,
      scrollable: bultenKaydirici(),
    );
    await t.tap(find.byKey(const ValueKey('geri')));
    await t.pumpAndSettle();
    expect(find.text('Bugünün gündemi kaydedildi'), findsOneWidget);
    expect(find.text("07.12 12:40 · Arşiv'de duruyor"), findsOneWidget);
  });

  testWidgets('kur ve duyuru yokken sıfır değil açıklama görünür', (t) async {
    await open(t);
    await bultenAc(t);
    expect(
      find.text("Henüz kur alınmadı. Özet'te ekranı aşağı çekip yenile."),
      findsOneWidget,
    );
    expect(find.text('Son 7 günde kayıtlı duyuru yok.'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    expect(find.textContaining('0,0000'), findsNothing);
  });

  testWidgets('arşiv günleri listeler ve kaydedilen günü açar', (t) async {
    await open(t, bulten: await doluBulten());
    await t.tap(find.byKey(const ValueKey('nav-Arşiv')));
    await t.pumpAndSettle();
    expect(find.text('2 gün kayıtlı · telefonda saklanır'), findsOneWidget);
    expect(find.text('Aralık 2026'), findsOneWidget);
    expect(find.textContaining('3 kur · '), findsOneWidget);
    expect(find.textContaining('kur yok · '), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('arsiv-2026-12-04')));
    await t.pumpAndSettle();
    expect(find.text('4 Aralık, Cuma'), findsOneWidget);
    expect(find.text('Arşiv kaydı · kaydedildi 04.12 18:05'), findsOneWidget);
    expect(
      find.text('Faiz kararı perşembe. Euro tarafını izle.'),
      findsOneWidget,
    );
    expect(find.text('TCMB gösterge kurları · bülten 04.12'), findsOneWidget);
    expect(find.text('44,2029'), findsOneWidget);
    // CHF bu bültende yok: tire yazılır.
    expect(find.text('—'), findsNWidgets(2));
    await t.tap(find.byKey(const ValueKey('geri')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('arsiv-2026-12-02')));
    await t.pumpAndSettle();
    expect(
      find.text('Kayıt anında telefonda TCMB bülteni yoktu.'),
      findsOneWidget,
    );
    // Alt menüden Özet'e dönülür.
    await t.tap(find.byKey(const ValueKey('nav-Özet')).last);
    await t.pumpAndSettle();
    expect(find.text('Piyasa özeti'), findsOneWidget);
  });

  testWidgets('boş arşivden bugünün gündemi açılır', (t) async {
    await open(t);
    await t.tap(find.byKey(const ValueKey('nav-Arşiv')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('arsiv-bugunu-kaydet')));
    await t.pumpAndSettle();
    expect(find.text('Bugün henüz kaydedilmedi'), findsOneWidget);
  });

  testWidgets('bülten ve arşiv ekranları küçük ekranda taşmaz', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      t,
      size: const Size(320, 640),
      kurlar: doluKurlar(),
      duyurular: doluDuyurular(),
      bulten: await doluBulten(),
    );
    await bultenAc(t);
    await t.drag(bultenKaydirici(), const Offset(0, -2000));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('nav-Arşiv')).last);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('arsiv-2026-12-04')));
    await t.pumpAndSettle();
    await t.drag(find.byType(Scrollable).last, const Offset(0, -2000));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
