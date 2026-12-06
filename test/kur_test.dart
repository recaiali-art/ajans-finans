import 'dart:io';

import 'package:ajans_finans/domain/kur.dart';
import 'package:flutter_test/flutter_test.dart';

final _ornek = File('test/fixtures/tcmb_today.xml').readAsStringSync();
final _an = DateTime.utc(2026, 12, 4, 13);

void main() {
  group('TCMB bülteni okuma', () {
    test('tarih, bülten numarası ve kurlar okunur', () {
      final b = tcmbBulteniOku(_ornek, alindi: _an);
      expect(b.tarih, DateTime(2026, 12, 4));
      expect(b.bultenNo, '2026/229');
      expect(b.kurlar.map((k) => k.kod), ['USD', 'EUR', 'GBP', 'JPY', 'XDR']);
      final usd = b.kur('USD')!;
      expect(usd.ad, 'ABD DOLARI');
      expect(usd.birim, 1);
      expect(usd.alis, 44.1234);
      expect(usd.satis, 44.2029);
      expect(usd.efektifSatis, 44.2692);
    });

    test('birim kaynaktaki gibi kalır (JPY 100)', () {
      expect(tcmbBulteniOku(_ornek, alindi: _an).kur('JPY')!.birim, 100);
    });

    test('kaynakta boş değer sıfır değil null olur', () {
      final xdr = tcmbBulteniOku(_ornek, alindi: _an).kur('XDR')!;
      expect(xdr.alis, 60.1234);
      expect(xdr.satis, isNull);
      expect(xdr.efektifAlis, isNull);
      expect(xdr.ad, 'ÖZEL ÇEKME HAKKI (SDR)');
    });

    test('DTD içeren belge reddedilir', () {
      expect(
        () => tcmbBulteniOku('<!DOCTYPE x [<!ENTITY a "b">]><Tarih_Date/>', alindi: _an),
        throwsFormatException,
      );
    });

    test('yanlış kök, bozuk XML, kursuz bülten ve bozuk tarih reddedilir', () {
      for (final metin in [
        '<rss/>',
        '<Tarih_Date Tarih="04.12.2026"',
        '<Tarih_Date Tarih="04.12.2026"></Tarih_Date>',
        '<Tarih_Date Tarih="dün"><Currency CurrencyCode="USD"/></Tarih_Date>',
      ]) {
        expect(() => tcmbBulteniOku(metin, alindi: _an), throwsFormatException, reason: metin);
      }
    });

    test('kayda yazılıp geri okunan bülten aynıdır', () {
      final b = tcmbBulteniOku(_ornek, alindi: _an);
      final g = KurBulteni.fromJson(b.toJson());
      expect(g.tarih, b.tarih);
      expect(g.bultenNo, b.bultenNo);
      expect(g.alindi, _an);
      expect(g.kur('XDR')!.satis, isNull);
      expect(g.kur('JPY')!.birim, 100);
      expect(g.toJson(), b.toJson());
    });
  });

  group('bülten ne kadar güncel', () {
    // 2026-12-02 Çarşamba, 12-04 Cuma, 12-05 Cumartesi, 12-07 Pazartesi.
    test('yayın saatinden önce bir önceki iş günü beklenir', () {
      expect(beklenenBultenGunu(DateTime(2026, 12, 2, 10)), DateTime(2026, 12, 1));
      expect(beklenenBultenGunu(DateTime(2026, 12, 7, 9)), DateTime(2026, 12, 4));
    });

    test('15:30 sonrası bugünün bülteni beklenir', () {
      expect(beklenenBultenGunu(DateTime(2026, 12, 2, 15, 30)), DateTime(2026, 12, 2));
      expect(beklenenBultenGunu(DateTime(2026, 12, 2, 15, 29)), DateTime(2026, 12, 1));
    });

    test('hafta sonu cuma bülteni günceldir', () {
      expect(kurDurumu(DateTime(2026, 12, 4), DateTime(2026, 12, 5, 12)), KurDurumu.guncel);
      expect(kurDurumu(DateTime(2026, 12, 4), DateTime(2026, 12, 7, 11)), KurDurumu.guncel);
    });

    test('bir iş günü geride kalan bülten gecikmeli, daha eskisi eski', () {
      final simdi = DateTime(2026, 12, 2, 16);
      expect(kurDurumu(DateTime(2026, 12, 2), simdi), KurDurumu.guncel);
      expect(kurDurumu(DateTime(2026, 12, 1), simdi), KurDurumu.gecikmeli);
      expect(kurDurumu(DateTime(2026, 11, 30), simdi), KurDurumu.eski);
    });
  });

  group('özet kutuları', () {
    test('sıra USD, EUR, GBP, CHF', () {
      expect(ozetKurKodlari, ['USD', 'EUR', 'GBP', 'CHF']);
    });

    test('büyük değer döviz satış; yoksa null', () {
      final b = tcmbBulteniOku(_ornek, alindi: _an);
      expect(kutuDegeri(b.kur('USD')), b.kur('USD')!.satis);
      expect(kutuDegeri(null), isNull);
      expect(kutuDegeri(const Kur(kod: 'XXX', ad: 'X', birim: 1)), isNull);
    });
  });
}
