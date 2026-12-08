import 'package:ajans_finans/core/format.dart';
import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/domain/bulten.dart';
import 'package:ajans_finans/domain/kayit.dart';
import 'package:ajans_finans/domain/kur.dart';
import 'package:ajans_finans/state/bulten_denetleyici.dart';
import 'package:flutter_test/flutter_test.dart';

Kur _kur(String kod, double satis) =>
    Kur(kod: kod, ad: kod, birim: 1, alis: satis - 0.1, satis: satis);

final _kurlar = KurBulteni(
  tarih: DateTime(2026, 12, 5),
  bultenNo: '2026/230',
  kurlar: [
    _kur('USD', 42.5),
    _kur('EUR', 49.5),
    _kur('JPY', 0.28),
    _kur('GBP', 56.6),
  ],
  alindi: DateTime.utc(2026, 12, 7, 5, 10),
);

Duyuru _duyuru(String baslik, DateTime? yayin) => Duyuru(
  baslik: baslik,
  baglanti: 'https://www.ecb.europa.eu/$baslik',
  bilgi: KaynakBilgisi(
    kaynak: 'ECB',
    yayin: yayin,
    alindi: DateTime.utc(2026, 12, 7, 9),
  ),
);

void main() {
  // Pazartesi 7 Aralık 2026, 12:40 İstanbul.
  final simdi = DateTime.utc(2026, 12, 7, 9, 40);

  test('gün Türkiye takvimiyle bulunur', () {
    expect(
      istanbulGunu(DateTime.utc(2026, 12, 7, 20, 59)),
      DateTime(2026, 12, 7),
    );
    // 21:00 UTC Türkiye'de ertesi gün 00:00'dır.
    expect(istanbulGunu(DateTime.utc(2026, 12, 7, 21)), DateTime(2026, 12, 8));
  });

  test('bültene son 7 günün duyuruları girer, en yenisi başta', () {
    final secilen = bultenDuyurulari([
      _duyuru('eski', DateTime.utc(2026, 11, 29)),
      _duyuru('dun', DateTime.utc(2026, 12, 6, 10)),
      _duyuru('bes-gun', DateTime.utc(2026, 12, 2)),
      _duyuru('zamansiz', null),
    ], simdi);
    expect(secilen.map((d) => d.baslik), ['dun', 'bes-gun']);
  });

  test('bültende yalnız Özet kurları tutulur; hiçbiri yoksa kur yok', () {
    final b = bultenKurlari(_kurlar)!;
    expect(b.kurlar.map((k) => k.kod), ['USD', 'EUR', 'GBP']);
    expect(b.tarih, _kurlar.tarih);
    expect(b.alindi, _kurlar.alindi);
    expect(bultenKurlari(null), isNull);
    final sadeceJpy = KurBulteni(
      tarih: DateTime(2026, 12, 5),
      bultenNo: '1',
      kurlar: [_kur('JPY', 0.28)],
      alindi: simdi,
    );
    expect(bultenKurlari(sadeceJpy), isNull);
  });

  test('not kırpılır ve sınırı aşmaz', () {
    final b = bultenHazirla(
      simdi: simdi,
      kurBulteni: null,
      duyurular: const [],
      not: '  ${'a' * (notSiniri + 20)}  ',
    );
    expect(b.not.length, notSiniri);
    expect(b.gun, DateTime(2026, 12, 7));
    expect(b.kaydedildi, simdi);
    expect(b.kurBulteni, isNull);
  });

  test('arşiv satırı özeti eksik bölümü sıfır yazmaz', () {
    final dolu = bultenHazirla(
      simdi: simdi,
      kurBulteni: _kurlar,
      duyurular: [_duyuru('dun', DateTime.utc(2026, 12, 6))],
      not: 'Euro tarafını izle',
    );
    expect(bultenOzeti(dolu), '3 kur · 1 duyuru · not var');
    final bos = bultenHazirla(
      simdi: simdi,
      kurBulteni: null,
      duyurular: const [],
      not: '',
    );
    expect(bultenOzeti(bos), 'kur yok · duyuru yok');
  });

  test(
    'aynı gün iki kez kaydedilince tek kayıt kalır ve güncellenir',
    () async {
      var an = simdi;
      final d = BultenDenetleyici(
        kayitlar: KayitDeposu(BellekDepo()),
        saat: () => an,
      );
      await d.yukle();
      expect(d.bugunku, isNull);
      await d.kaydet(kurBulteni: _kurlar, duyurular: const [], not: 'ilk');
      an = simdi.add(const Duration(hours: 3));
      await d.kaydet(kurBulteni: _kurlar, duyurular: const [], not: 'ikinci');
      expect(d.arsiv, hasLength(1));
      expect(d.bugunku!.not, 'ikinci');
      expect(d.bugunku!.kaydedildi, an);
      // Ertesi gün yeni kayıt açılır; önceki gün olduğu gibi kalır.
      an = DateTime.utc(2026, 12, 8, 6);
      expect(d.bugunku, isNull);
      expect(d.oncekiKayit!.not, 'ikinci');
      await d.kaydet(kurBulteni: null, duyurular: const [], not: '');
      expect(d.arsiv.map((b) => gunAnahtari(b.gun)), [
        '2026-12-08',
        '2026-12-07',
      ]);
    },
  );

  test('tarih biçimleri', () {
    expect(tamTarih(DateTime(2026, 12, 7)), '7 Aralık 2026, Pazartesi');
    expect(gunBasligi(DateTime(2026, 12, 7)), '7 Aralık, Pazartesi');
    expect(ayYil(DateTime(2026, 11, 28)), 'Kasım 2026');
    expect(ayKisaAdlari[11], 'ARA');
    expect(gunIki(DateTime(2026, 12, 7)), '07');
  });
}
