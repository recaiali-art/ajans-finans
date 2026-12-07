import 'dart:convert';
import 'dart:io';

import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/domain/duyuru.dart';
import 'package:ajans_finans/domain/kayit.dart';
import 'package:ajans_finans/sources/duyuru_besleme.dart';
import 'package:ajans_finans/sources/kaynak_hatasi.dart';
import 'package:ajans_finans/state/duyuru_denetleyici.dart';
import 'package:ajans_finans/ui/widgets/duyuru_satiri.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _oku(String ad) => File('test/fixtures/$ad').readAsStringSync();

final _alindi = DateTime.utc(2026, 12, 7, 9, 35);

http.Response _yanit(String metin, {int kod = 200, String tur = 'text/xml'}) =>
    http.Response.bytes(utf8.encode(metin), kod, headers: {'content-type': tur});

Duyuru _d(String kaynak, String baslik, DateTime? yayin, {DateTime? alindi}) =>
    Duyuru(
      baslik: baslik,
      baglanti: 'https://example.org/$kaynak/$baslik',
      bilgi: KaynakBilgisi(
        kaynak: kaynak,
        yayin: yayin,
        alindi: alindi ?? _alindi,
      ),
    );

void main() {
  group('TCMB beslemesi (Atom)', () {
    final liste = beslemeOku(
      _oku('tcmb_basin.xml'),
      DuyuruKaynagi.tcmb,
      alindi: _alindi,
    );

    test('başlık, https bağlantı ve kaynak okunur', () {
      expect(liste, hasLength(3));
      final ilk = liste.first;
      expect(
        ilk.baslik,
        'Türk Lirası Likidite Yönetimine İlişkin Basın Duyurusu (2026-51)',
      );
      expect(ilk.baglanti, startsWith('https://www.tcmb.gov.tr/'));
      expect(ilk.bilgi.kaynak, 'TCMB');
      expect(ilk.bilgi.alindi, _alindi);
    });

    test('İstanbul saati UTC olarak saklanır', () {
      expect(liste.first.bilgi.yayin, DateTime.utc(2026, 11, 26, 15, 27, 14));
      expect(duyuruZamani(liste.first.bilgi.yayin), '26.11 18:27');
    });

    test('saati verilmeyen duyuruda yalnız gün yazılır', () {
      expect(duyuruZamani(liste[1].bilgi.yayin), '26.11');
    });
  });

  group('RSS beslemeleri', () {
    test('FED: HTML karakterleri çözülür, GMT İstanbul saatine çevrilir', () {
      final l = beslemeOku(
        _oku('fed_monetary.xml'),
        DuyuruKaynagi.fed,
        alindi: _alindi,
      );
      expect(l, hasLength(2));
      expect(l.first.baslik, startsWith("Minutes of the Board's discount"));
      expect(l.first.bilgi.yayin, DateTime.utc(2026, 11, 24, 19));
      expect(duyuruZamani(l.first.bilgi.yayin), '24.11 22:00');
    });

    test('ECB: baştaki boşluk atılır, +0100 dikkate alınır', () {
      final l = beslemeOku(
        _oku('ecb_press.xml'),
        DuyuruKaynagi.ecb,
        alindi: _alindi,
      );
      expect(l.first.baslik, startsWith('Philip R. Lane:'));
      expect(l.first.bilgi.yayin, DateTime.utc(2026, 12, 4, 13));
      expect(duyuruZamani(l.first.bilgi.yayin), '04.12 16:00');
    });

    test('okunamayan zaman "zaman bilinmiyor" olur, uydurulmaz', () {
      expect(rssZamaniOku('dün akşam'), isNull);
      expect(tcmbZamaniOku('26 Xyz 2026'), isNull);
      expect(duyuruZamani(null), 'zaman bilinmiyor');
    });

    test('XML değilse ya da kayıt yoksa biçim hatası', () {
      expect(
        () => beslemeOku('<html>', DuyuruKaynagi.fed, alindi: _alindi),
        throwsFormatException,
      );
      expect(
        () => beslemeOku(
          '<rss><channel></channel></rss>',
          DuyuruKaynagi.fed,
          alindi: _alindi,
        ),
        throwsFormatException,
      );
    });
  });

  group('bağlantı denetimi', () {
    test('yalnız kaynağın kendi alan adı kabul edilir', () {
      expect(
        guvenliBaglanti('http://www.tcmb.gov.tr/x', DuyuruKaynagi.tcmb),
        'https://www.tcmb.gov.tr/x',
      );
      expect(
        guvenliBaglanti('https://tcmb.gov.tr.kotu.com/x', DuyuruKaynagi.tcmb),
        isNull,
      );
      expect(
        guvenliBaglanti('javascript:alert(1)', DuyuruKaynagi.ecb),
        isNull,
      );
      expect(guvenliBaglanti('/goreli/yol', DuyuruKaynagi.fed), isNull);
    });

    test('başka alan adına giden kayıt beslemeden atlanır', () {
      const rss =
          '<rss><channel>'
          '<item><title>A</title><link>https://evil.example/a</link></item>'
          '<item><title>B</title><link>https://www.federalreserve.gov/b</link></item>'
          '</channel></rss>';
      final l = beslemeOku(rss, DuyuruKaynagi.fed, alindi: _alindi);
      expect(l.map((d) => d.baslik), ['B']);
    });
  });

  group('birleştirme', () {
    test('yenilenen kaynağın eskisi değişir, diğerleri kalır; yeniden eskiye', () {
      final eski = [
        _d('FED', 'eski fed', DateTime.utc(2026, 11, 1)),
        _d('ECB', 'eski ecb', DateTime.utc(2026, 11, 2)),
      ];
      final s = duyurulariBirlestir(eski, {
        DuyuruKaynagi.fed: [
          _d('FED', 'yeni fed', DateTime.utc(2026, 12, 1)),
          _d('FED', 'saatsiz', null),
        ],
      });
      expect(s.map((d) => d.baslik), ['yeni fed', 'eski ecb', 'saatsiz']);
    });

    test('aynı bağlantı bir kez saklanır, kaynak başına sınır var', () {
      final cok = [
        for (var i = 0; i < 30; i++)
          _d('ECB', 'd${i % 25}', DateTime.utc(2026, 12, 1, i % 25)),
      ];
      final s = duyurulariBirlestir(const [], {DuyuruKaynagi.ecb: cok});
      expect(s, hasLength(kaynakBasinaDuyuru));
    });

    test('son kontrol, kaynağın en yeni indirme zamanıdır', () {
      final l = [
        _d('FED', 'a', null, alindi: DateTime.utc(2026, 12, 5)),
        _d('FED', 'b', null, alindi: DateTime.utc(2026, 12, 6)),
      ];
      expect(sonKontrol(l, DuyuruKaynagi.fed), DateTime.utc(2026, 12, 6));
      expect(sonKontrol(l, DuyuruKaynagi.ecb), isNull);
    });
  });

  group('denetleyici', () {
    DuyuruDenetleyici kur(
      Future<http.Response> Function(http.Request) yanit,
      KayitDeposu depo,
    ) => DuyuruDenetleyici(
      kayitlar: depo,
      besleme: DuyuruBeslemesi(
        istemci: MockClient(yanit),
        saat: () => _alindi,
      ),
    );

    test('doğru adreslere gidilir, hepsi kaydedilir', () async {
      final gidenler = <String>[];
      final depo = KayitDeposu(BellekDepo());
      final d = kur((r) async {
        gidenler.add(r.url.toString());
        if (r.url.host.contains('tcmb')) {
          return _yanit(_oku('tcmb_basin.xml'), tur: 'text/html');
        }
        if (r.url.host.contains('federalreserve')) {
          return _yanit(_oku('fed_monetary.xml'));
        }
        return _yanit(_oku('ecb_press.xml'));
      }, depo);
      await d.yukle();
      await d.yenile();
      expect(gidenler.toSet(), {for (final k in DuyuruKaynagi.values) k.adres});
      expect(d.hatalar, isEmpty);
      expect(d.duyurular, hasLength(7));
      expect(depo.kayitlar.duyurular, hasLength(7));
      expect(d.duyurular.first.bilgi.kaynak, 'ECB');
    });

    test('bir kaynak düşerse eski kaydı kalır ve hata yazılır', () async {
      final depo = KayitDeposu(BellekDepo());
      await depo.degistir(
        (k) => k.copyWith(
          duyurular: [
            _d('FED', 'eski fed', DateTime.utc(2026, 12, 5, 6),
                alindi: DateTime.utc(2026, 12, 5, 6)),
          ],
        ),
      );
      final d = kur((r) async {
        if (r.url.host.contains('federalreserve')) return _yanit('', kod: 503);
        if (r.url.host.contains('tcmb')) return _yanit(_oku('tcmb_basin.xml'));
        return _yanit(_oku('ecb_press.xml'));
      }, depo);
      await d.yukle();
      await d.yenile();
      expect(d.hatalar, {DuyuruKaynagi.fed: HataTuru.sunucu});
      expect(d.duyurular.where((x) => x.bilgi.kaynak == 'FED').single.baslik,
          'eski fed');
      expect(sonKontrol(d.duyurular, DuyuruKaynagi.fed),
          DateTime.utc(2026, 12, 5, 6));
    });

    test('internet yoksa liste değişmez, her kaynak hata verir', () async {
      final depo = KayitDeposu(BellekDepo());
      final d = kur((_) async => throw const SocketException('yok'), depo);
      await d.yukle();
      await d.yenile();
      expect(d.duyurular, isEmpty);
      expect(d.hatalar.values.toSet(), {HataTuru.baglanti});
      expect(d.hatalar, hasLength(3));
    });

    test('kayıtlar yeniden açılınca duyurular geri gelir', () async {
      final bellek = BellekDepo();
      final d = kur((r) async {
        if (r.url.host.contains('tcmb')) return _yanit(_oku('tcmb_basin.xml'));
        if (r.url.host.contains('federalreserve')) {
          return _yanit(_oku('fed_monetary.xml'));
        }
        return _yanit(_oku('ecb_press.xml'));
      }, KayitDeposu(bellek));
      await d.yukle();
      await d.yenile();
      final ikinci = KayitDeposu(bellek);
      await ikinci.yukle();
      expect(ikinci.kayitlar.duyurular, hasLength(7));
      expect(ikinci.kayitlar.duyurular.first.bilgi.yayin,
          DateTime.utc(2026, 12, 4, 13));
    });
  });
}
