// Merkez bankası duyurularının kaynakları ve iş kuralları. Flutter'a bağlı
// değildir. Duyurunun kendisi (başlık, bağlantı, kaynak ve zaman) kayit.dart
// içindeki [Duyuru] modelidir.
import 'kayit.dart';

/// Duyuruların geldiği resmi kaynaklar. Liste `docs/kararlar.md` → Veri
/// kaynakları ile aynıdır; yeni kaynak proje sahibinin onayıyla eklenir.
enum DuyuruKaynagi {
  tcmb(
    kisaAd: 'TCMB',
    yonelme: "TCMB'ye",
    uzunAd: 'TCMB basın duyuruları',
    adres:
        'https://www.tcmb.gov.tr/wps/wcm/connect/TR/TCMB+TR/Bottom+Menu/Diger/RSS/Basin+Duyurulari',
    alanAdi: 'tcmb.gov.tr',
    ingilizce: false,
  ),
  fed(
    kisaAd: 'FED',
    yonelme: "FED'e",
    uzunAd: 'FED para politikası',
    adres: 'https://www.federalreserve.gov/feeds/press_monetary.xml',
    alanAdi: 'federalreserve.gov',
    ingilizce: true,
  ),
  ecb(
    kisaAd: 'ECB',
    yonelme: "ECB'ye",
    uzunAd: 'ECB basın',
    adres: 'https://www.ecb.europa.eu/rss/press.html',
    alanAdi: 'ecb.europa.eu',
    ingilizce: true,
  );

  const DuyuruKaynagi({
    required this.kisaAd,
    required this.yonelme,
    required this.uzunAd,
    required this.adres,
    required this.alanAdi,
    required this.ingilizce,
  });

  /// Kayıtta ve rozet içinde yazan kısa ad ("TCMB").
  final String kisaAd;

  /// Yönelme halinde ad ("FED'e ulaşılamadı").
  final String yonelme;

  /// Satırdaki kaynak yazısı ("FED para politikası").
  final String uzunAd;

  /// Beslemenin adresi.
  final String adres;

  /// Duyuru bağlantıları yalnız bu alan adına (ve alt alan adlarına) izinlidir.
  final String alanAdi;

  /// Başlıklar kaynağın kendi dilinde durur; İngilizce olanlarda bu yazılır.
  final bool ingilizce;

  static DuyuruKaynagi? kisaAddan(String ad) {
    for (final k in values) {
      if (k.kisaAd == ad) return k;
    }
    return null;
  }
}

/// Özet ekranında gösterilen duyuru sayısı.
const ozetteDuyuruSayisi = 3;

/// Her kaynaktan saklanan en fazla duyuru.
const kaynakBasinaDuyuru = 20;

/// Bağlantıyı denetler: yalnız kaynağın kendi alan adına giden adresler kabul
/// edilir. `http` adresler `https`'e çevrilir (TCMB beslemesi http verir).
/// Uygun değilse null.
String? guvenliBaglanti(String ham, DuyuruKaynagi kaynak) {
  final uri = Uri.tryParse(ham.trim());
  if (uri == null || !uri.hasAuthority) return null;
  if (uri.scheme != 'https' && uri.scheme != 'http') return null;
  final host = uri.host.toLowerCase();
  if (host != kaynak.alanAdi && !host.endsWith('.${kaynak.alanAdi}')) {
    return null;
  }
  return uri.replace(scheme: 'https').toString();
}

/// Yeni indirilen duyuruları eski kayıtla birleştirir. Başarıyla indirilen
/// kaynağın eski duyuruları yenisiyle değişir; indirilemeyen kaynağın eski
/// duyuruları tarihleriyle olduğu gibi kalır. Sonuç yeniden eskiye sıralıdır;
/// zamanı bilinmeyenler sona gider.
List<Duyuru> duyurulariBirlestir(
  List<Duyuru> eski,
  Map<DuyuruKaynagi, List<Duyuru>> yeni,
) {
  final yenilenen = {for (final k in yeni.keys) k.kisaAd};
  final sonuc = <Duyuru>[
    for (final d in eski)
      if (!yenilenen.contains(d.bilgi.kaynak)) d,
  ];
  for (final e in yeni.entries) {
    final gorulen = <String>{};
    final liste = [
      for (final d in e.value)
        if (gorulen.add(d.baglanti)) d,
    ];
    liste.sort(_yenidenEskiye);
    sonuc.addAll(liste.take(kaynakBasinaDuyuru));
  }
  sonuc.sort(_yenidenEskiye);
  return sonuc;
}

int _yenidenEskiye(Duyuru a, Duyuru b) {
  final x = a.bilgi.yayin;
  final y = b.bilgi.yayin;
  if (x == null && y == null) return 0;
  if (x == null) return 1;
  if (y == null) return -1;
  return y.compareTo(x);
}

/// Bir kaynağın son başarılı kontrol anı: o kaynaktan kayıtlı duyuruların en
/// yeni indirilme zamanı. Hiç kayıt yoksa null.
DateTime? sonKontrol(List<Duyuru> liste, DuyuruKaynagi kaynak) {
  DateTime? en;
  for (final d in liste) {
    if (d.bilgi.kaynak != kaynak.kisaAd) continue;
    if (en == null || d.bilgi.alindi.isAfter(en)) en = d.bilgi.alindi;
  }
  return en;
}
