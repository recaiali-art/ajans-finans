// TCMB gösterge kurları: model, ayrıştırma ve "ne kadar güncel" kuralı.
// Flutter'a bağlı değildir.
import 'package:xml/xml.dart';

/// Tek bir döviz kuru. Değerler TCMB'nin verdiği birim içindir
/// (ör. JPY için 100 birim); ekranda birim ayrıca yazılır.
class Kur {
  const Kur({
    required this.kod,
    required this.ad,
    required this.birim,
    this.alis,
    this.satis,
    this.efektifAlis,
    this.efektifSatis,
  });

  final String kod;
  final String ad;
  final int birim;

  /// Döviz alış / satış. Kaynakta boşsa null (sıfır değil).
  final double? alis;
  final double? satis;
  final double? efektifAlis;
  final double? efektifSatis;

  Map<String, Object?> toJson() => {
    'kod': kod,
    'ad': ad,
    'birim': birim,
    'alis': alis,
    'satis': satis,
    'efektifAlis': efektifAlis,
    'efektifSatis': efektifSatis,
  };

  factory Kur.fromJson(Map<String, Object?> j) => Kur(
    kod: j['kod']! as String,
    ad: j['ad']! as String,
    birim: (j['birim']! as num).toInt(),
    alis: (j['alis'] as num?)?.toDouble(),
    satis: (j['satis'] as num?)?.toDouble(),
    efektifAlis: (j['efektifAlis'] as num?)?.toDouble(),
    efektifSatis: (j['efektifSatis'] as num?)?.toDouble(),
  );
}

/// Bir günün TCMB kur bülteni.
class KurBulteni {
  const KurBulteni({
    required this.tarih,
    required this.bultenNo,
    required this.kurlar,
    required this.alindi,
  });

  /// Bültenin günü (saat yok). TCMB bu günü hem kurların geçerli olduğu gün
  /// hem yayın günü olarak verir; saat bilgisi kaynakta yoktur.
  final DateTime tarih;
  final String bultenNo;
  final List<Kur> kurlar;

  /// Uygulamanın bülteni indirdiği an (cihaz saati).
  final DateTime alindi;

  Kur? kur(String kod) {
    for (final k in kurlar) {
      if (k.kod == kod) return k;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'tarih': _gun(tarih),
    'bultenNo': bultenNo,
    'alindi': alindi.toUtc().toIso8601String(),
    'kurlar': [for (final k in kurlar) k.toJson()],
  };

  factory KurBulteni.fromJson(Map<String, Object?> j) => KurBulteni(
    tarih: DateTime.parse(j['tarih']! as String),
    bultenNo: j['bultenNo']! as String,
    alindi: DateTime.parse(j['alindi']! as String),
    kurlar: [
      for (final k in j['kurlar']! as List) Kur.fromJson(k as Map<String, Object?>),
    ],
  );
}

/// TCMB `today.xml` biçimini okur. Biçim beklenen gibi değilse
/// [FormatException] fırlatır. DTD/ENTITY içeren belgeler güvenlik için
/// reddedilir.
KurBulteni tcmbBulteniOku(String metin, {required DateTime alindi}) {
  final ust = metin.toUpperCase();
  if (ust.contains('<!DOCTYPE') || ust.contains('<!ENTITY')) {
    throw const FormatException('XML DTD kabul edilmez');
  }
  final XmlDocument belge;
  try {
    belge = XmlDocument.parse(metin);
  } on XmlException catch (e) {
    throw FormatException('XML okunamadı: ${e.message}');
  }
  final kok = belge.rootElement;
  if (kok.name.local != 'Tarih_Date') {
    throw const FormatException('Beklenmeyen kök öğe');
  }
  final tarih = _tcmbTarihi(kok.getAttribute('Tarih'));
  final kurlar = <Kur>[];
  for (final c in kok.findElements('Currency')) {
    final kod = (c.getAttribute('CurrencyCode') ?? '').trim();
    if (kod.isEmpty) continue;
    kurlar.add(
      Kur(
        kod: kod,
        ad: _metin(c, 'Isim') ?? kod,
        birim: int.tryParse(_metin(c, 'Unit') ?? '') ?? 1,
        alis: _sayi(c, 'ForexBuying'),
        satis: _sayi(c, 'ForexSelling'),
        efektifAlis: _sayi(c, 'BanknoteBuying'),
        efektifSatis: _sayi(c, 'BanknoteSelling'),
      ),
    );
  }
  if (kurlar.isEmpty) throw const FormatException('Bültende kur yok');
  return KurBulteni(
    tarih: tarih,
    bultenNo: (kok.getAttribute('Bulten_No') ?? '').trim(),
    kurlar: kurlar,
    alindi: alindi,
  );
}

/// Bülten ne kadar güncel?
enum KurDurumu {
  /// Beklenen en yeni bülten bu.
  guncel,

  /// Bugünün bülteni bekleniyor ama henüz gelmedi (ya da indirilemedi).
  gecikmeli,

  /// Bülten birden fazla iş günü eski.
  eski,
}

/// TCMB gösterge kurları iş günlerinde 15:30 civarında yayınlanır.
/// [simdi] İstanbul saatiyle verilmelidir. Resmî tatiller bilinmez; tatil
/// günlerinde bülten "gecikmeli" görünebilir, "eski" görünmez.
KurDurumu kurDurumu(DateTime bultenGunu, DateTime simdi) {
  final beklenen = beklenenBultenGunu(simdi);
  final bulten = _gunOnly(bultenGunu);
  if (!bulten.isBefore(beklenen)) return KurDurumu.guncel;
  // Bir önceki iş günü: bir gün gecikme (ör. tatil ya da yayın saati) kabul.
  if (!bulten.isBefore(_oncekiIsGunu(beklenen))) return KurDurumu.gecikmeli;
  return KurDurumu.eski;
}

/// Şu an yayınlanmış olması beklenen en yeni bültenin günü.
DateTime beklenenBultenGunu(DateTime simdi) {
  final bugun = _gunOnly(simdi);
  final yayinlandi = simdi.hour > 15 || (simdi.hour == 15 && simdi.minute >= 30);
  if (_isGunu(bugun) && yayinlandi) return bugun;
  return _oncekiIsGunu(bugun);
}

DateTime _oncekiIsGunu(DateTime gun) {
  var d = gun.subtract(const Duration(days: 1));
  while (!_isGunu(d)) {
    d = d.subtract(const Duration(days: 1));
  }
  return d;
}

bool _isGunu(DateTime d) => d.weekday <= DateTime.friday;

DateTime _gunOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _tcmbTarihi(String? s) {
  final p = (s ?? '').trim().split('.');
  if (p.length != 3) throw const FormatException('Bülten tarihi okunamadı');
  final g = int.tryParse(p[0]), a = int.tryParse(p[1]), y = int.tryParse(p[2]);
  if (g == null || a == null || y == null || a < 1 || a > 12 || g < 1 || g > 31) {
    throw const FormatException('Bülten tarihi okunamadı');
  }
  return DateTime(y, a, g);
}

String? _metin(XmlElement e, String ad) {
  final t = e.getElement(ad)?.innerText.trim();
  return (t == null || t.isEmpty) ? null : t;
}

double? _sayi(XmlElement e, String ad) {
  final t = _metin(e, ad);
  return t == null ? null : double.tryParse(t);
}

String _gun(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Özet ekranındaki kur kutuları, gösterim sırasıyla (proje sahibi seçti,
/// 2026-12-06).
const ozetKurKodlari = ['USD', 'EUR', 'GBP', 'CHF'];

/// Kutuda büyük yazılan değer: TCMB döviz satış (proje sahibi seçti).
/// Kaynakta boşsa null döner; ekranda "—" yazılır, sıfır yazılmaz.
double? kutuDegeri(Kur? kur) => kur?.satis;

/// TCMB kurları 4 ondalık basamakla verir; ekranda da öyle yazılır.
const kurBasamak = 4;
