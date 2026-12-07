import 'package:ajans_finans/data/depo.dart';
import 'package:ajans_finans/data/kayit_deposu.dart';
import 'package:ajans_finans/domain/kayit.dart';
import 'package:ajans_finans/domain/kur.dart';
import 'package:ajans_finans/domain/takip.dart';
import 'package:ajans_finans/state/takip_denetleyici.dart';
import 'package:flutter_test/flutter_test.dart';

TakipKalemi _k(String id, {String? kur}) =>
    TakipKalemi(id: id, ad: id, kurKodu: kur, eklendi: DateTime(2026, 12, 7));

List<String> _idler(List<TakipKalemi> l) => [for (final k in l) k.id];

void main() {
  final simdi = DateTime(2026, 12, 7, 8);

  group('kalem oluşturma', () {
    test('kur kalemi Türkçe adıyla oluşur, not kırpılır', () {
      final (k, h) = kurKalemiOlustur(
        liste: const [],
        kod: 'GBP',
        not: '  okul  ',
        id: '1',
        simdi: simdi,
      );
      expect(h, isNull);
      expect(k!.ad, 'GBP · İngiliz sterlini');
      expect(k.kurKodu, 'GBP');
      expect(k.not, 'okul');
    });

    test('kur seçilmezse, listede varsa ya da bilinmiyorsa eklenmez', () {
      expect(
        kurKalemiOlustur(liste: const [], kod: null, id: '1', simdi: simdi).$2,
        TakipHatasi.kurYok,
      );
      expect(
        kurKalemiOlustur(liste: const [], kod: 'JPY', id: '1', simdi: simdi).$2,
        TakipHatasi.kurYok,
      );
      expect(
        kurKalemiOlustur(
          liste: [_k('a', kur: 'USD')],
          kod: 'USD',
          id: '1',
          simdi: simdi,
        ).$2,
        TakipHatasi.kurZatenVar,
      );
    });

    test('not 80 harfi geçemez', () {
      final uzun = 'a' * 81;
      expect(
        kurKalemiOlustur(
          liste: const [],
          kod: 'USD',
          not: uzun,
          id: '1',
          simdi: simdi,
        ).$2,
        TakipHatasi.notUzun,
      );
      expect(
        serbestKalemOlustur(ad: 'x', not: uzun, id: '1', simdi: simdi).$2,
        TakipHatasi.notUzun,
      );
      expect(
        serbestKalemOlustur(ad: 'x', not: 'a' * 80, id: '1', simdi: simdi).$2,
        isNull,
      );
    });

    test('kendi kaleminde ad gerekli, bağlantı yalnız http/https', () {
      expect(
        serbestKalemOlustur(ad: '  ', id: '1', simdi: simdi).$2,
        TakipHatasi.adBos,
      );
      expect(
        serbestKalemOlustur(
          ad: 'x',
          baglanti: 'tuik.gov.tr',
          id: '1',
          simdi: simdi,
        ).$2,
        TakipHatasi.baglantiGecersiz,
      );
      expect(
        serbestKalemOlustur(
          ad: 'x',
          baglanti: 'javascript:alert(1)',
          id: '1',
          simdi: simdi,
        ).$2,
        TakipHatasi.baglantiGecersiz,
      );
      final (k, h) = serbestKalemOlustur(
        ad: ' Faiz ',
        baglanti: ' https://tcmb.gov.tr ',
        id: '1',
        simdi: simdi,
      );
      expect(h, isNull);
      expect(k!.ad, 'Faiz');
      expect(k.kurKodu, isNull);
      expect(k.baglanti, 'https://tcmb.gov.tr');
      expect(
        serbestKalemOlustur(ad: 'x', id: '1', simdi: simdi).$1!.baglanti,
        isNull,
      );
    });

    test('eklenebilir kurlar listede olmayanlardır', () {
      expect(eklenebilirKurlar([_k('a', kur: 'EUR')]), ['USD', 'GBP', 'CHF']);
    });
  });

  group('liste işlemleri', () {
    final l = [_k('a'), _k('b'), _k('c'), _k('d')];

    test('taşıma Flutter sıralama listesi gibi çalışır', () {
      expect(_idler(takipTasi(l, 0, 2)), ['b', 'a', 'c', 'd']);
      expect(_idler(takipTasi(l, 0, 4)), ['b', 'c', 'd', 'a']);
      expect(_idler(takipTasi(l, 3, 0)), ['d', 'a', 'b', 'c']);
      expect(_idler(takipTasi(l, 9, 0)), ['a', 'b', 'c', 'd']);
    });

    test('silinen kalem Geri al ile eski yerine döner, çoğalmaz', () {
      final silindi = takipSil(l, 'b');
      expect(_idler(silindi), ['a', 'c', 'd']);
      final geri = takipGeriKoy(silindi, l[1], 1);
      expect(_idler(geri), ['a', 'b', 'c', 'd']);
      expect(_idler(takipGeriKoy(geri, l[1], 1)), ['a', 'b', 'c', 'd']);
      expect(_idler(takipGeriKoy(const [], l[1], 5)), ['b']);
    });
  });

  group('fiyat', () {
    final bulten = KurBulteni(
      tarih: DateTime(2026, 12, 4),
      bultenNo: '1',
      alindi: DateTime(2026, 12, 4, 16),
      kurlar: const [
        Kur(kod: 'USD', ad: 'ABD DOLARI', birim: 1, alis: 44.1, satis: 44.2),
      ],
    );

    test('kur kaleminde TCMB satış ve bülten günü', () {
      final f = takipFiyati(_k('a', kur: 'USD'), bulten, simdi)!;
      expect(f.satis, 44.2);
      expect(f.bultenGunu, DateTime(2026, 12, 4));
      expect(f.durum, KurDurumu.guncel);
    });

    test('bültende olmayan kur sıfır değil null', () {
      expect(takipFiyati(_k('a', kur: 'CHF'), bulten, simdi)!.satis, isNull);
    });

    test('kendi kaleminde ya da bülten yokken fiyat yok', () {
      expect(takipFiyati(_k('a'), bulten, simdi), isNull);
      expect(takipFiyati(_k('a', kur: 'USD'), null, simdi), isNull);
    });
  });

  test('denetleyici değişiklikleri kayıt dosyasına yazar', () async {
    final depo = BellekDepo();
    final t = TakipDenetleyici(kayitlar: KayitDeposu(depo), saat: () => simdi);
    expect(await t.kurEkle('USD'), isNull);
    expect(await t.kurEkle('USD'), TakipHatasi.kurZatenVar);
    expect(await t.serbestEkle(ad: 'Faiz'), isNull);
    await t.tasi(1, 0);
    // Dosyadan yeniden okunduğunda sıra korunur.
    final yeniden = Kayitlar.fromJson(await depo.oku());
    expect(
      [for (final k in yeniden.takipListesi) k.ad],
      ['Faiz', 'USD · Amerikan doları'],
    );
    final sonuc = await t.sil(yeniden.takipListesi.first.id);
    expect(sonuc!.$2, 0);
    expect(t.liste.length, 1);
    // Aynı anda eklenen iki kalemin kimliği farklıdır.
    expect(_idler(yeniden.takipListesi).toSet().length, 2);
  });
}
