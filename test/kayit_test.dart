import 'dart:convert';
import 'dart:io';

import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/domain/kayit.dart';
import 'package:ajans_finans/domain/kur.dart';
import 'package:flutter_test/flutter_test.dart';

final _bulten = tcmbBulteniOku(
  File('test/fixtures/tcmb_today.xml').readAsStringSync(),
  alindi: DateTime.utc(2026, 12, 4, 13),
);

final _duyuru = Duyuru(
  baslik: 'Faiz kararı',
  baglanti: 'https://example.org/1',
  bilgi: KaynakBilgisi(
    kaynak: 'ECB',
    yayin: DateTime.utc(2026, 12, 4, 12, 15),
    alindi: DateTime.utc(2026, 12, 4, 13),
  ),
);

final _kalem = TakipKalemi(
  id: 'k1',
  ad: 'Dolar',
  kurKodu: 'USD',
  not: 'Kira için',
  eklendi: DateTime.utc(2026, 12, 1),
);

Kayitlar _dolu() => Kayitlar(
  kurBulteni: _bulten,
  duyurular: [_duyuru],
  takipListesi: [_kalem],
).bulteniKaydet(
  GunlukBulten(
    gun: DateTime(2026, 12, 4),
    kaydedildi: DateTime.utc(2026, 12, 4, 18),
    kurBulteni: _bulten,
    duyurular: [_duyuru],
    not: 'Sakin gün',
  ),
);

/// JSON'a yazıp geri okur (dosyadaki gibi).
Kayitlar _gidipGel(Kayitlar k) =>
    Kayitlar.fromJson(jsonDecode(jsonEncode(k.toJson())) as Map<String, Object?>);

void main() {
  group('veri modeli', () {
    test('bütün bölümler yazılıp aynen geri okunur', () {
      final k = _gidipGel(_dolu());
      expect(k.toJson(), _dolu().toJson());
      expect(k.kurBulteni!.kur('USD')!.satis, 44.2029);
      expect(k.duyurular.single.bilgi.kaynak, 'ECB');
      expect(k.takipListesi.single.not, 'Kira için');
      expect(k.arsiv['2026-12-04']!.not, 'Sakin gün');
      expect(k.arsiv['2026-12-04']!.kurBulteni!.bultenNo, '2026/229');
    });

    test('her kayıt kaynağını ve zamanını taşır; bilinmeyen zaman null kalır', () {
      final d = Duyuru(
        baslik: 'Basın notu',
        baglanti: 'https://example.org/2',
        bilgi: KaynakBilgisi(kaynak: 'FED', alindi: DateTime.utc(2026, 12, 5)),
      );
      final g = _gidipGel(Kayitlar(duyurular: [d])).duyurular.single;
      expect(g.bilgi.kaynak, 'FED');
      expect(g.bilgi.yayin, isNull);
      expect(g.bilgi.alindi, DateTime.utc(2026, 12, 5));
    });

    test('aynı gün ikinci kez kaydedilince arşivde çoğalmaz', () {
      final k = _dolu().bulteniKaydet(
        GunlukBulten(
          gun: DateTime(2026, 12, 4),
          kaydedildi: DateTime.utc(2026, 12, 4, 20),
          not: 'Güncellendi',
        ),
      );
      expect(k.arsiv.length, 1);
      expect(k.arsiv['2026-12-04']!.not, 'Güncellendi');
    });

    test('ilk biçimdeki kur önbelleği (sürümsüz) okunur', () {
      final eski = jsonDecode(jsonEncode({'kurBulteni': _bulten.toJson()}))
          as Map<String, Object?>;
      final k = Kayitlar.fromJson(eski);
      expect(k.kurBulteni!.bultenNo, '2026/229');
      expect(k.takipListesi, isEmpty);
      expect(k.toJson()['surum'], Kayitlar.surum);
    });

    test('bozuk bir kayıt atlanır, diğerleri kaybolmaz', () {
      final j = jsonDecode(jsonEncode(_dolu().toJson())) as Map<String, Object?>;
      (j['takipListesi']! as List).add({'ad': 'kimliksiz'});
      j['kurBulteni'] = {'tarih': 'bozuk'};
      final k = Kayitlar.fromJson(j);
      expect(k.kurBulteni, isNull);
      expect(k.takipListesi.single.id, 'k1');
      expect(k.duyurular, hasLength(1));
      expect(k.arsiv, hasLength(1));
    });

    test('daha yeni sürümle yapılmış kayıt okunmaz', () {
      expect(() => Kayitlar.fromJson({'surum': Kayitlar.surum + 1}), throwsFormatException);
    });
  });

  group('kayıt deposu', () {
    test('değişiklik dosyaya yazılır ve yeniden açılışta okunur', () async {
      final depo = BellekDepo();
      await KayitDeposu(depo).degistir((k) => k.copyWith(takipListesi: [_kalem]));
      final yeni = KayitDeposu(depo);
      await yeni.yukle();
      expect(yeni.kayitlar.takipListesi.single.ad, 'Dolar');
    });

    test('art arda yazmalar birbirini ezmez', () async {
      final depo = BellekDepo();
      final d = KayitDeposu(depo);
      await Future.wait([
        d.degistir((k) => k.copyWith(kurBulteni: _bulten)),
        d.degistir((k) => k.copyWith(takipListesi: [_kalem])),
        d.degistir((k) => k.copyWith(duyurular: [_duyuru])),
      ]);
      final k = Kayitlar.fromJson(await depo.oku());
      expect(k.kurBulteni, isNotNull);
      expect(k.takipListesi, hasLength(1));
      expect(k.duyurular, hasLength(1));
    });

    test('yeni sürümün kaydı eski uygulama tarafından ezilmez', () async {
      final depo = BellekDepo({'surum': Kayitlar.surum + 1, 'gelecek': true});
      final d = KayitDeposu(depo);
      await d.degistir((k) => k.copyWith(takipListesi: [_kalem]));
      expect(d.yazilamaz, isTrue);
      expect((await depo.oku())['gelecek'], isTrue);
    });
  });

  group('dosya deposu', () {
    late Directory klasor;
    setUp(() => klasor = Directory.systemTemp.createTempSync('ajans'));
    tearDown(() => klasor.deleteSync(recursive: true));

    test('yazılan belge geri okunur', () async {
      final d = DosyaDepo(klasor: () async => klasor);
      await d.yaz(_dolu().toJson());
      expect(Kayitlar.fromJson(await d.oku()).arsiv, hasLength(1));
    });

    test('bozuk dosya silinmez, kopyası saklanır', () async {
      File('${klasor.path}/ajans_finans.json').writeAsStringSync('{yarım');
      final d = DosyaDepo(klasor: () async => klasor);
      expect(await d.oku(), isEmpty);
      expect(File('${klasor.path}/ajans_finans.json.bozuk').readAsStringSync(), '{yarım');
    });
  });
}
