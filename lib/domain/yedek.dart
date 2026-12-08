// Yedek dosyasının kuralları: dosya adı, dosyanın içeriği ve geri yüklemede
// dosyanın okunması. Yedek, telefondaki kayıt belgesiyle aynı biçimdedir
// (AGENTS.md); başına yalnız hangi uygulamaya ait olduğu ve alındığı an
// eklenir. Flutter'a bağlı değildir.
import 'dart:convert';

import 'bulten.dart';
import 'kayit.dart';

/// Yedek dosyasında uygulamayı tanıtan alan.
const yedekUygulamaAdi = 'ajans-finans';

/// "ajans-finans-yedek-2026-12-08.json" (gün Türkiye takvimine göre).
String yedekDosyaAdi(DateTime simdi) =>
    'ajans-finans-yedek-${gunAnahtari(istanbulGunu(simdi))}.json';

/// Yedek dosyasının metni. Son yedek bilgisi dosyaya girmez: o, telefonun
/// kendi bilgisidir.
String yedekMetni(Kayitlar k, DateTime simdi) {
  final j = Kayitlar(
    kurBulteni: k.kurBulteni,
    duyurular: k.duyurular,
    takipListesi: k.takipListesi,
    arsiv: k.arsiv,
  ).toJson()..remove('sonYedek');
  return const JsonEncoder.withIndent(' ').convert({
    'uygulama': yedekUygulamaAdi,
    'yedekAlindi': simdi.toUtc().toIso8601String(),
    ...j,
  });
}

/// Yedek dosyası okunamadığında nedeni.
enum YedekHatasi {
  /// Ajans Finans yedeği değil ya da bozuk.
  bozuk,

  /// Uygulamanın daha yeni bir sürümüyle alınmış.
  yeniSurum,
}

/// Okunan yedek: içindeki kayıtlar ve alındığı an (eski dosyalarda yok).
class Yedek {
  const Yedek({required this.kayitlar, this.alindi});

  final Kayitlar kayitlar;
  final DateTime? alindi;
}

/// Seçilen dosyanın metnini okur. Ya yedeği ya da hatayı döndürür.
/// Uygulamanın kendi kayıt dosyası (başlıksız) da yedek sayılır; eski
/// sürümlerin dosyaları her zaman açılır.
(Yedek?, YedekHatasi?) yedekOku(String metin) {
  Object? ham;
  try {
    ham = jsonDecode(metin);
  } on FormatException {
    return (null, YedekHatasi.bozuk);
  }
  if (ham is! Map<String, Object?>) return (null, YedekHatasi.bozuk);
  final bizim =
      ham['uygulama'] == yedekUygulamaAdi ||
      ham['surum'] is num ||
      ham.containsKey('kurBulteni');
  if (!bizim) return (null, YedekHatasi.bozuk);
  final Kayitlar k;
  try {
    k = Kayitlar.fromJson(ham);
  } on FormatException {
    return (null, YedekHatasi.yeniSurum);
  }
  final a = ham['yedekAlindi'];
  return (
    Yedek(kayitlar: k, alindi: a is String ? DateTime.tryParse(a) : null),
    null,
  );
}

/// Geri yüklemede telefona yazılacak kayıtlar: yedektekiler, şu anki son
/// yedek bilgisiyle (o bilgi telefona aittir, yedekle değişmez).
Kayitlar geriYuklenecek(Kayitlar simdiki, Kayitlar yedekteki) => Kayitlar(
  kurBulteni: yedekteki.kurBulteni,
  duyurular: yedekteki.duyurular,
  takipListesi: yedekteki.takipListesi,
  arsiv: yedekteki.arsiv,
  sonYedek: simdiki.sonYedek,
);
