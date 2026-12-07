import 'package:ajans_finans/app.dart';
import 'package:ajans_finans/state/kur_denetleyici.dart';
import 'package:ajans_finans/state/takip_denetleyici.dart';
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
    DateTime? now,
  }) async {
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      AjansFinansApp(
        kurlar: kurlar ?? bosKurlar(),
        takip: takip ?? bosTakip(),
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
    expect(find.text('Merkez bankaları'), findsOneWidget);
    expect(find.text('Takip listem'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Günlük bülten'), 200);
    expect(find.text('Günlük bülten'), findsOneWidget);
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
      'Haberler': 'Merkez bankası duyuruları burada listelenecek.',
      'Arşiv': 'Kaydettiğin günlük bültenler burada duracak.',
      'Daha': 'Ayarlar ve yedek burada olacak.',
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
      expect(
        find.text('Kaydettiğin günlük bültenler burada duracak.'),
        findsOneWidget,
      );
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
}
