// Takip listesinin saf iş kuralları: kalem oluşturma, doğrulama, ekleme,
// silme, sıralama ve kur kalemlerinin fiyatı. Flutter'a bağlı değildir.
import 'kayit.dart';
import 'kur.dart';

/// Takip listesine eklenebilen kurlar (Özet'teki kurlarla aynı).
const takipKurKodlari = ozetKurKodlari;

/// Kurların Türkçe adları.
const kurAdlari = {
  'USD': 'Amerikan doları',
  'EUR': 'Euro',
  'GBP': 'İngiliz sterlini',
  'CHF': 'İsviçre frangı',
};

/// Kısa notun en çok uzunluğu (harf).
const notSiniri = 80;

/// Özet ekranında gösterilen kalem sayısı (listenin en üsttekileri).
const ozetteTakipSayisi = 3;

/// Ekleme formundaki sorun. Ekranda açıklaması yazılır.
enum TakipHatasi {
  adBos('Bir ad yaz.'),
  kurYok('Bir kur seç.'),
  kurZatenVar('Bu kur zaten listende.'),
  notUzun('Not en çok $notSiniri harf olabilir.'),
  baglantiGecersiz('Bağlantı http:// ya da https:// ile başlamalı.');

  const TakipHatasi(this.aciklama);
  final String aciklama;
}

/// Bir kur kalemi oluşturur. Fiyat kalemde saklanmaz; son bültenden okunur.
/// Sorun varsa kalem yerine hata döner.
(TakipKalemi?, TakipHatasi?) kurKalemiOlustur({
  required List<TakipKalemi> liste,
  required String? kod,
  String not = '',
  required String id,
  required DateTime simdi,
}) {
  if (kod == null || !takipKurKodlari.contains(kod))
    return (null, TakipHatasi.kurYok);
  if (liste.any((k) => k.kurKodu == kod))
    return (null, TakipHatasi.kurZatenVar);
  final n = not.trim();
  if (n.length > notSiniri) return (null, TakipHatasi.notUzun);
  return (
    TakipKalemi(
      id: id,
      ad: '$kod · ${kurAdlari[kod]}',
      kurKodu: kod,
      not: n,
      eklendi: simdi,
    ),
    null,
  );
}

/// Kullanıcının kendi kalemini oluşturur (fiyatsız: ad, not, bağlantı).
(TakipKalemi?, TakipHatasi?) serbestKalemOlustur({
  required String ad,
  String not = '',
  String baglanti = '',
  required String id,
  required DateTime simdi,
}) {
  final a = ad.trim();
  if (a.isEmpty) return (null, TakipHatasi.adBos);
  final n = not.trim();
  if (n.length > notSiniri) return (null, TakipHatasi.notUzun);
  final b = baglanti.trim();
  if (b.isNotEmpty && !baglantiGecerli(b))
    return (null, TakipHatasi.baglantiGecersiz);
  return (
    TakipKalemi(
      id: id,
      ad: a,
      not: n,
      baglanti: b.isEmpty ? null : b,
      eklendi: simdi,
    ),
    null,
  );
}

/// Yalnız http ve https bağlantıları kabul edilir.
bool baglantiGecerli(String s) {
  final u = Uri.tryParse(s.trim());
  return u != null &&
      (u.scheme == 'http' || u.scheme == 'https') &&
      u.host.isNotEmpty;
}

/// Listede henüz olmayan kurlar.
List<String> eklenebilirKurlar(List<TakipKalemi> liste) => [
  for (final k in takipKurKodlari)
    if (!liste.any((t) => t.kurKodu == k)) k,
];

/// Kalemi listenin sonuna ekler.
List<TakipKalemi> takipEkle(List<TakipKalemi> liste, TakipKalemi k) => [
  ...liste,
  k,
];

/// Kalemi listeden çıkarır.
List<TakipKalemi> takipSil(List<TakipKalemi> liste, String id) => [
  for (final k in liste)
    if (k.id != id) k,
];

/// Silinen kalemi eski yerine geri koyar (Geri al).
List<TakipKalemi> takipGeriKoy(
  List<TakipKalemi> liste,
  TakipKalemi k,
  int sira,
) {
  if (liste.any((t) => t.id == k.id)) return liste;
  final yeni = [...liste];
  yeni.insert(sira.clamp(0, yeni.length), k);
  return yeni;
}

/// Kalemi [eski] sıradan [yeni] sıraya taşır. [yeni], kalem listeden
/// çıkarılmadan önceki sıraya göredir (Flutter'ın sıralama listesi gibi).
List<TakipKalemi> takipTasi(List<TakipKalemi> liste, int eski, int yeni) {
  if (eski < 0 || eski >= liste.length) return liste;
  final l = [...liste];
  final k = l.removeAt(eski);
  var hedef = yeni > eski ? yeni - 1 : yeni;
  hedef = hedef.clamp(0, l.length);
  l.insert(hedef, k);
  return l;
}

/// Bir kur kaleminin ekrandaki fiyatı: TCMB satış ve bülten günü.
class TakipFiyati {
  const TakipFiyati({
    required this.satis,
    required this.bultenGunu,
    required this.durum,
  });

  /// Bültende bu kur yoksa ya da satış boşsa null (sıfır değil).
  final double? satis;
  final DateTime bultenGunu;
  final KurDurumu durum;
}

/// Kur kalemi için fiyat. Kur kalemi değilse ya da hiç bülten yoksa null.
TakipFiyati? takipFiyati(TakipKalemi k, KurBulteni? b, DateTime simdi) {
  final kod = k.kurKodu;
  if (kod == null || b == null) return null;
  return TakipFiyati(
    satis: kutuDegeri(b.kur(kod)),
    bultenGunu: b.tarih,
    durum: kurDurumu(b.tarih, simdi),
  );
}
