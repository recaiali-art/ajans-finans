import 'dart:convert';
import 'dart:io';

import 'package:ajans_finans/app.dart';
import 'package:ajans_finans/core/surum.dart';
import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/domain/kayit.dart';
import 'package:ajans_finans/domain/yedek.dart';
import 'package:ajans_finans/state/yedek_denetleyici.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

TakipKalemi _kalem(String id) =>
    TakipKalemi(id: id, ad: 'Kalem $id', eklendi: DateTime.utc(2026, 12, 1));

Kayitlar _kayit(int kalem) =>
    Kayitlar(takipListesi: [for (var i = 0; i < kalem; i++) _kalem('k$i')]);

void main() {
  group('yedek dosyası', () {
    final simdi = DateTime.utc(2026, 12, 8, 22, 30); // İstanbul'da 9 Aralık

    test('dosya adı Türkiye gününü taşır', () {
      expect(yedekDosyaAdi(simdi), 'ajans-finans-yedek-2026-12-09.json');
    });

    test('yazılan yedek geri okunur, son yedek bilgisi dosyaya girmez', () {
      final k = _kayit(2).copyWith(
        sonYedek: YedekBilgisi(alindi: simdi, dosyaAdi: 'eski.json'),
      );
      final metin = yedekMetni(k, simdi);
      final ham = jsonDecode(metin) as Map<String, Object?>;
      expect(ham['uygulama'], 'ajans-finans');
      expect(ham['surum'], Kayitlar.surum);
      expect(ham.containsKey('sonYedek'), isFalse);
      final (y, h) = yedekOku(metin);
      expect(h, isNull);
      expect(y!.alindi, simdi);
      expect(y.kayitlar.takipListesi.map((t) => t.id), ['k0', 'k1']);
    });

    test('uygulamanın kendi kayıt dosyası da yedek sayılır', () {
      final (y, h) = yedekOku(jsonEncode(_kayit(1).toJson()));
      expect(h, isNull);
      expect(y!.alindi, isNull);
      expect(y.kayitlar.takipListesi, hasLength(1));
    });

    test('bozuk ya da başka dosya okunmaz', () {
      expect(yedekOku('bu json değil').$2, YedekHatasi.bozuk);
      expect(yedekOku('[1,2]').$2, YedekHatasi.bozuk);
      expect(yedekOku('{"ad":"başka uygulama"}').$2, YedekHatasi.bozuk);
    });

    test('daha yeni sürümün yedeği okunmaz', () {
      final metin = jsonEncode({'uygulama': 'ajans-finans', 'surum': 99});
      expect(yedekOku(metin).$2, YedekHatasi.yeniSurum);
    });

    test('geri yüklemede telefonun son yedek bilgisi korunur', () {
      final bilgi = YedekBilgisi(alindi: simdi, dosyaAdi: 'a.json');
      final sonuc = geriYuklenecek(
        _kayit(0).copyWith(sonYedek: bilgi),
        _kayit(3),
      );
      expect(sonuc.takipListesi, hasLength(3));
      expect(sonuc.sonYedek!.dosyaAdi, 'a.json');
    });

    test('son yedek bilgisi kayıt belgesinde saklanır', () {
      final k = Kayitlar(
        sonYedek: YedekBilgisi(alindi: simdi, dosyaAdi: 'a.json'),
      );
      final geri = Kayitlar.fromJson(k.toJson());
      expect(geri.sonYedek!.alindi, simdi);
    });

    test('Daha sekmesindeki sürüm pubspec.yaml ile aynı', () {
      final satir = File('pubspec.yaml')
          .readAsLinesSync()
          .firstWhere((s) => s.startsWith('version:'));
      expect(satir.split(':')[1].trim().split('+').first, uygulamaSurumu);
    });
  });

  group('yedek denetleyicisi', () {
    test('dışa aktarınca dosya yazılır ve son yedek kaydedilir', () async {
      final dosyalar = SahteYedekDosyalari();
      final kayitlar = KayitDeposu(BellekDepo(_kayit(2).toJson()));
      final y = bosYedek(kayitlar: kayitlar, dosyalar: dosyalar);
      expect(await y.disaAktar(), DisaAktarma.kaydedildi);
      expect(dosyalar.kaydedilenAd, 'ajans-finans-yedek-2026-12-08.json');
      expect(
        yedekOku(dosyalar.kaydedilenMetin!).$1!.kayitlar.takipListesi,
        hasLength(2),
      );
      expect(kayitlar.kayitlar.sonYedek!.dosyaAdi, dosyalar.kaydedilenAd);
    });

    test('vazgeçilirse son yedek değişmez', () async {
      final dosyalar = SahteYedekDosyalari()..kaydetsin = false;
      final y = bosYedek(dosyalar: dosyalar);
      expect(await y.disaAktar(), DisaAktarma.vazgecildi);
      expect(y.simdiki.sonYedek, isNull);
    });

    test('geri yükleme önce kopya alır, geri al eski veriyi koyar', () async {
      final kopya = BellekDepo();
      var yenilendi = 0;
      final kayitlar = KayitDeposu(BellekDepo(_kayit(6).toJson()));
      final y = bosYedek(
        kayitlar: kayitlar,
        kopya: kopya,
        yenile: () async => yenilendi++,
      );
      await y.geriYukle(Yedek(kayitlar: _kayit(5)));
      expect(kayitlar.kayitlar.takipListesi, hasLength(5));
      expect(Kayitlar.fromJson(kopya.veri).takipListesi, hasLength(6));
      expect(await y.geriAl(), isTrue);
      expect(kayitlar.kayitlar.takipListesi, hasLength(6));
      expect(yenilendi, 2);
    });

    test('seçilen dosya bozuksa veriye dokunulmaz', () async {
      final dosyalar = SahteYedekDosyalari()..acilacak = 'bozuk';
      final kayitlar = KayitDeposu(BellekDepo(_kayit(1).toJson()));
      final y = bosYedek(kayitlar: kayitlar, dosyalar: dosyalar);
      final (yedek, h) = await y.dosyaSec();
      expect(yedek, isNull);
      expect(h, YedekHatasi.bozuk);
      await kayitlar.yukle();
      expect(kayitlar.kayitlar.takipListesi, hasLength(1));
    });
  });

  group('Daha sekmesi', () {
    setUpAll(loadFonts);

    Future<void> ac(WidgetTester t, YedekDenetleyici yedek) async {
      t.view.physicalSize = const Size(780, 1688);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        AjansFinansApp(
          kurlar: bosKurlar(),
          takip: bosTakip(),
          duyurular: bosDuyurular(),
          bulten: bosBulten(),
          yedek: yedek,
          now: DateTime(2026, 12, 8, 14),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('nav-Daha')));
      await t.pumpAndSettle();
    }

    testWidgets('boşken yedek alınmadığı ve kur olmadığı yazar', (t) async {
      await ac(t, bosYedek());
      expect(find.text('Henüz yedek alınmadı'), findsOneWidget);
      expect(find.text('0 kalem'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.text(uygulamaSurumu), findsOneWidget);
    });

    testWidgets('dışa aktarınca şerit ve son yedek görünür', (t) async {
      await ac(t, bosYedek());
      await t.tap(find.byKey(const ValueKey('yedek-disa')));
      await t.pumpAndSettle();
      expect(find.text('Yedek kaydedildi · 08.12 14:10'), findsOneWidget);
      expect(find.text('Son yedek 08.12.2026 14:10'), findsOneWidget);
    });

    testWidgets('geri yükleme onay ister, sonra Geri al sunar', (t) async {
      final dosyalar = SahteYedekDosyalari()
        ..acilacak = yedekMetni(_kayit(5), DateTime.utc(2026, 12, 3, 19));
      final kayitlar = KayitDeposu(BellekDepo(_kayit(6).toJson()));
      await ac(t, bosYedek(kayitlar: kayitlar, dosyalar: dosyalar));
      await t.tap(find.byKey(const ValueKey('yedek-geri')));
      await t.pumpAndSettle();
      expect(find.text('Yedek geri yüklensin mi?'), findsOneWidget);
      expect(find.text('03.12 22:00 · 5 kalem · 0 gün'), findsOneWidget);
      expect(find.text('6 kalem · 0 gün'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('yedek-onay')));
      await t.pumpAndSettle();
      expect(find.text('03.12 yedeği geri yüklendi'), findsOneWidget);
      expect(find.text('5 kalem'), findsOneWidget);
      await t.tap(find.text('Geri al'));
      await t.pumpAndSettle();
      expect(find.text('6 kalem'), findsOneWidget);
    });

    testWidgets('bozuk dosyada uyarı kartı çıkar', (t) async {
      final dosyalar = SahteYedekDosyalari()..acilacak = '{"x":1}';
      await ac(t, bosYedek(dosyalar: dosyalar));
      await t.tap(find.byKey(const ValueKey('yedek-geri')));
      await t.pumpAndSettle();
      expect(find.text('Bu dosya okunamadı'), findsOneWidget);
    });
  });
}
