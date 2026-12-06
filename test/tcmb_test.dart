import 'dart:convert';
import 'dart:io';

import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/sources/kaynak_hatasi.dart';
import 'package:ajans_finans/sources/tcmb.dart';
import 'package:ajans_finans/state/kur_denetleyici.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _ornek = File('test/fixtures/tcmb_today.xml').readAsStringSync();

TcmbKaynagi _kaynak(Future<http.Response> Function(http.Request) yanit) =>
    TcmbKaynagi(istemci: MockClient(yanit), saat: () => DateTime.utc(2026, 12, 4, 13));

/// Yanıt gövdesi UTF-8 bayt olarak verilir (TCMB dosyası Türkçe harf içerir).
http.Response _xml(String metin, [int kod = 200]) => http.Response.bytes(
  utf8.encode(metin),
  kod,
  headers: {'content-type': 'application/xml'},
);

Matcher _hata(HataTuru tur) =>
    throwsA(isA<KaynakHatasi>().having((h) => h.tur, 'tür', tur));

void main() {
  group('TCMB kaynağı', () {
    test('başarılı yanıt bülten olarak okunur', () async {
      final b = await _kaynak((_) async => _xml(_ornek)).getir();
      expect(b.kur('GBP')!.ad, 'İNGİLİZ STERLİNİ');
      expect(b.alindi, DateTime.utc(2026, 12, 4, 13));
    });

    test('doğru adrese gidilir', () async {
      Uri? giden;
      await _kaynak((r) async {
        giden = r.url;
        return _xml(_ornek);
      }).getir();
      expect(giden.toString(), tcmbKurAdresi);
    });

    test('sunucu hatası sınıflanır', () async {
      await expectLater(_kaynak((_) async => _xml('', 503)).getir(), _hata(HataTuru.sunucu));
    });

    test('bağlantı hatası sınıflanır', () async {
      await expectLater(
        _kaynak((_) async => throw const SocketException('yok')).getir(),
        _hata(HataTuru.baglanti),
      );
      await expectLater(
        _kaynak((_) async => throw http.ClientException('yok')).getir(),
        _hata(HataTuru.baglanti),
      );
    });

    test('biçimsiz yanıt sınıflanır', () async {
      await expectLater(_kaynak((_) async => _xml('<html/>')).getir(), _hata(HataTuru.bicim));
    });
  });

  group('kur denetleyicisi', () {
    test('yenileme bülteni kaydeder, yeniden açılışta kayıttan okunur', () async {
      final depo = BellekDepo();
      final d = KurDenetleyici(
        kayitlar: KayitDeposu(depo),
        kaynak: _kaynak((_) async => _xml(_ornek)),
      );
      await d.yenile();
      expect(d.bulten!.bultenNo, '2026/229');
      expect(d.sonHata, isNull);

      final yeni = KurDenetleyici(
        kayitlar: KayitDeposu(depo),
        kaynak: _kaynak((_) async => throw const SocketException('yok')),
      );
      await yeni.yukle();
      expect(yeni.bulten!.kur('USD')!.alis, 44.1234);
    });

    test('internet yoksa eski bülten tarihiyle kalır ve hata görünür', () async {
      final depo = BellekDepo();
      await KurDenetleyici(
        kayitlar: KayitDeposu(depo),
        kaynak: _kaynak((_) async => _xml(_ornek)),
      ).yenile();

      final d = KurDenetleyici(
        kayitlar: KayitDeposu(depo),
        kaynak: _kaynak((_) async => throw const SocketException('yok')),
      );
      await d.yukle();
      await d.yenile();
      expect(d.bulten!.tarih, DateTime(2026, 12, 4));
      expect(d.sonHata, HataTuru.baglanti);
      expect(d.yukleniyor, isFalse);
    });

    test('hiç kayıt yokken hata olursa bülten boş kalır', () async {
      final d = KurDenetleyici(
        kayitlar: KayitDeposu(BellekDepo()),
        kaynak: _kaynak((_) async => _xml('', 500)),
      );
      await d.yukle();
      await d.yenile();
      expect(d.bulten, isNull);
      expect(d.sonHata, HataTuru.sunucu);
    });

    test('bozuk kayıt uygulamayı düşürmez', () async {
      final d = KurDenetleyici(
        kayitlar: KayitDeposu(BellekDepo({'kurBulteni': {'tarih': 'bozuk'}})),
        kaynak: _kaynak((_) async => _xml('', 500)),
      );
      await d.yukle();
      expect(d.bulten, isNull);
    });
  });
}
