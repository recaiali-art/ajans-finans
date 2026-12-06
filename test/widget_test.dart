import 'package:ajans_finans/app.dart';
import 'package:ajans_finans/state/kur_denetleyici.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> open(
    WidgetTester t, {
    Size size = const Size(390, 844),
    KurDenetleyici? kurlar,
    DateTime? now,
  }) async {
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      AjansFinansApp(
        kurlar: kurlar ?? bosKurlar(),
        now: now ?? DateTime(2026, 12, 7, 8),
      ),
    );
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
    // Rakam içeren tek metin tarih satırıdır.
    final rakamli = find.byWidgetPredicate(
      (w) => w is Text && RegExp(r'\d').hasMatch(w.data ?? ''),
    );
    expect(rakamli, findsOneWidget);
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

  testWidgets('dört kur kutusu TCMB satışı ve bülten tarihiyle görünür', (t) async {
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
}
