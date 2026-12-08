// Günlük bülten ve arşivin iş kuralları. Flutter'a bağlı değildir.
// Bülten, "Bugünün gündemi" ekranında görünenin kaydedildiği halidir:
// o anki kurlar, son günlerin duyuruları ve kullanıcının notu.
import 'kayit.dart';
import 'kur.dart';

/// Bültene giren duyurular: kayıt anından geriye bu kadar gün içinde
/// yayımlananlar (proje sahibi onayladı, 2026-12-08).
const bultenDuyuruGunu = 7;

/// Günün notu en çok bu kadar harf olur.
const notSiniri = 500;

/// Bir anın Türkiye takvimindeki günü (saatsiz). Türkiye 2016'dan beri
/// UTC+3'tür.
DateTime istanbulGunu(DateTime an) {
  final t = an.toUtc().add(const Duration(hours: 3));
  return DateTime(t.year, t.month, t.day);
}

/// Bülten için duyuruları seçer: son [bultenDuyuruGunu] günde yayımlananlar,
/// en yenisi başta. Yayın zamanı bilinmeyen duyuru hangi güne ait olduğu
/// bilinmediği için alınmaz.
List<Duyuru> bultenDuyurulari(List<Duyuru> hepsi, DateTime simdi) {
  final sinir = simdi.toUtc().subtract(const Duration(days: bultenDuyuruGunu));
  final secilen = [
    for (final d in hepsi)
      if (d.bilgi.yayin != null && !d.bilgi.yayin!.toUtc().isBefore(sinir)) d,
  ]..sort((a, b) => b.bilgi.yayin!.compareTo(a.bilgi.yayin!));
  return secilen;
}

/// Kayıttaki kur bülteninden yalnız Özet'teki kurları (USD, EUR, GBP, CHF)
/// tutar; bülten yoksa ya da bu kurların hiçbiri yoksa null döner.
KurBulteni? bultenKurlari(KurBulteni? b) {
  if (b == null) return null;
  final kurlar = [
    for (final kod in ozetKurKodlari)
      if (b.kur(kod) != null) b.kur(kod)!,
  ];
  if (kurlar.isEmpty) return null;
  return KurBulteni(
    tarih: b.tarih,
    bultenNo: b.bultenNo,
    kurlar: kurlar,
    alindi: b.alindi,
  );
}

/// Bugünün bültenini hazırlar. Aynı gün yeniden kaydedilirse arşivdeki kayıt
/// bununla değişir ([Kayitlar.bulteniKaydet]).
GunlukBulten bultenHazirla({
  required DateTime simdi,
  required KurBulteni? kurBulteni,
  required List<Duyuru> duyurular,
  required String not,
}) {
  final temiz = not.trim();
  return GunlukBulten(
    gun: istanbulGunu(simdi),
    kaydedildi: simdi,
    kurBulteni: bultenKurlari(kurBulteni),
    duyurular: bultenDuyurulari(duyurular, simdi),
    not: temiz.length > notSiniri ? temiz.substring(0, notSiniri) : temiz,
  );
}

/// Arşivdeki günler, en yenisi başta.
List<GunlukBulten> arsivSirali(Map<String, GunlukBulten> arsiv) =>
    arsiv.values.toList()..sort((a, b) => b.gun.compareTo(a.gun));

/// Arşiv satırındaki kısa özet: "4 kur · 3 duyuru · not var".
String bultenOzeti(GunlukBulten b) {
  final kur = b.kurBulteni?.kurlar.length ?? 0;
  return [
    if (kur == 0) 'kur yok' else '$kur kur',
    if (b.duyurular.isEmpty) 'duyuru yok' else '${b.duyurular.length} duyuru',
    if (b.not.isNotEmpty) 'not var',
  ].join(' · ');
}
