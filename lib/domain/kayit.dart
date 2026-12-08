// Uygulamanın bütün kalıcı verisinin modeli: kurlar, duyurular, takip listesi
// ve günlük bülten arşivi. Tek bir JSON belgesi olarak saklanır; yedek dosyası
// da aynı biçimdedir. Flutter'a bağlı değildir.
import 'kur.dart';

/// Bir verinin nereden ve ne zaman geldiği. Ekranda her verinin yanında
/// yazılır ("TCMB · 06.12 15:30").
class KaynakBilgisi {
  const KaynakBilgisi({required this.kaynak, required this.alindi, this.yayin});

  /// Kaynağın kısa adı (ör. "TCMB", "FED", "ECB").
  final String kaynak;

  /// Kaynağın veriyi yayınladığı an. Kaynak vermiyorsa null:
  /// ekranda "zaman bilinmiyor" yazılır, uydurulmaz.
  final DateTime? yayin;

  /// Uygulamanın veriyi indirdiği an (cihaz saati).
  final DateTime alindi;

  Map<String, Object?> toJson() => {
    'kaynak': kaynak,
    'yayin': yayin?.toUtc().toIso8601String(),
    'alindi': alindi.toUtc().toIso8601String(),
  };

  factory KaynakBilgisi.fromJson(Map<String, Object?> j) => KaynakBilgisi(
    kaynak: j['kaynak']! as String,
    yayin: _anOku(j['yayin']),
    alindi: DateTime.parse(j['alindi']! as String),
  );
}

/// Merkez bankası duyurusu. Haber metni kopyalanmaz: yalnız başlık, zaman ve
/// bağlantı saklanır.
class Duyuru {
  const Duyuru({
    required this.baslik,
    required this.baglanti,
    required this.bilgi,
  });

  final String baslik;
  final String baglanti;
  final KaynakBilgisi bilgi;

  Map<String, Object?> toJson() => {
    'baslik': baslik,
    'baglanti': baglanti,
    'bilgi': bilgi.toJson(),
  };

  factory Duyuru.fromJson(Map<String, Object?> j) => Duyuru(
    baslik: j['baslik']! as String,
    baglanti: j['baglanti']! as String,
    bilgi: KaynakBilgisi.fromJson(j['bilgi']! as Map<String, Object?>),
  );
}

/// Takip listesindeki bir kalem. Kur kalemlerinde [kurKodu] dolu olur ve fiyat
/// son kur bülteninden okunur; fiyat kalemin içinde saklanmaz.
class TakipKalemi {
  const TakipKalemi({
    required this.id,
    required this.ad,
    required this.eklendi,
    this.kurKodu,
    this.not = '',
    this.baglanti,
  });

  final String id;
  final String ad;
  final String? kurKodu;
  final String not;
  final String? baglanti;
  final DateTime eklendi;

  Map<String, Object?> toJson() => {
    'id': id,
    'ad': ad,
    'kurKodu': kurKodu,
    'not': not,
    'baglanti': baglanti,
    'eklendi': eklendi.toUtc().toIso8601String(),
  };

  factory TakipKalemi.fromJson(Map<String, Object?> j) => TakipKalemi(
    id: j['id']! as String,
    ad: j['ad']! as String,
    kurKodu: j['kurKodu'] as String?,
    not: (j['not'] as String?) ?? '',
    baglanti: j['baglanti'] as String?,
    eklendi: DateTime.parse(j['eklendi']! as String),
  );
}

/// Bir günün kaydedilmiş gündemi (arşiv). O günün kurları, duyuruları ve
/// notu, kaydedildiği haliyle saklanır. Aynı gün tekrar kaydedilirse bu kayıt
/// güncellenir, çoğalmaz.
class GunlukBulten {
  const GunlukBulten({
    required this.gun,
    required this.kaydedildi,
    this.kurBulteni,
    this.duyurular = const [],
    this.not = '',
  });

  /// Bültenin ait olduğu gün (saat yok, İstanbul takvimi).
  final DateTime gun;

  /// Kaydın yapıldığı an.
  final DateTime kaydedildi;
  final KurBulteni? kurBulteni;
  final List<Duyuru> duyurular;
  final String not;

  String get anahtar => gunAnahtari(gun);

  Map<String, Object?> toJson() => {
    'gun': anahtar,
    'kaydedildi': kaydedildi.toUtc().toIso8601String(),
    'kurBulteni': kurBulteni?.toJson(),
    'duyurular': [for (final d in duyurular) d.toJson()],
    'not': not,
  };

  factory GunlukBulten.fromJson(Map<String, Object?> j) {
    final kb = j['kurBulteni'];
    return GunlukBulten(
      gun: DateTime.parse(j['gun']! as String),
      kaydedildi: DateTime.parse(j['kaydedildi']! as String),
      kurBulteni: kb is Map<String, Object?> ? KurBulteni.fromJson(kb) : null,
      duyurular: [
        for (final d in (j['duyurular'] as List?) ?? const [])
          Duyuru.fromJson(d as Map<String, Object?>),
      ],
      not: (j['not'] as String?) ?? '',
    );
  }
}

/// Son dışa aktarılan yedeğin bilgisi (Daha sekmesinde gösterilir).
class YedekBilgisi {
  const YedekBilgisi({required this.alindi, required this.dosyaAdi});

  final DateTime alindi;
  final String dosyaAdi;

  Map<String, Object?> toJson() => {
    'alindi': alindi.toUtc().toIso8601String(),
    'dosyaAdi': dosyaAdi,
  };

  factory YedekBilgisi.fromJson(Map<String, Object?> j) => YedekBilgisi(
    alindi: DateTime.parse(j['alindi']! as String),
    dosyaAdi: j['dosyaAdi']! as String,
  );
}

/// Uygulamanın bütün kalıcı verisi. Değişmezdir; değiştirmek için
/// [copyWith] ile yenisi üretilir.
class Kayitlar {
  const Kayitlar({
    this.kurBulteni,
    this.duyurular = const [],
    this.takipListesi = const [],
    this.arsiv = const {},
    this.sonYedek,
  });

  /// Belge biçiminin sürümü. Biçim değişirse artırılır ve [Kayitlar.fromJson]
  /// eski sürümleri okumaya devam eder (eski yedekler yüklenebilmeli).
  static const surum = 1;

  /// Son başarılı kur bülteni (çevrimdışı gösterim için).
  final KurBulteni? kurBulteni;

  /// Son indirilen duyurular.
  final List<Duyuru> duyurular;

  /// Takip listesi, ekrandaki sırasıyla.
  final List<TakipKalemi> takipListesi;

  /// Günlük bülten arşivi; anahtar "YYYY-AA-GG".
  final Map<String, GunlukBulten> arsiv;

  /// Son dışa aktarılan yedek; hiç alınmadıysa null.
  final YedekBilgisi? sonYedek;

  Kayitlar copyWith({
    KurBulteni? kurBulteni,
    List<Duyuru>? duyurular,
    List<TakipKalemi>? takipListesi,
    Map<String, GunlukBulten>? arsiv,
    YedekBilgisi? sonYedek,
  }) => Kayitlar(
    kurBulteni: kurBulteni ?? this.kurBulteni,
    duyurular: duyurular ?? this.duyurular,
    takipListesi: takipListesi ?? this.takipListesi,
    arsiv: arsiv ?? this.arsiv,
    sonYedek: sonYedek ?? this.sonYedek,
  );

  /// Günün bültenini arşive ekler; o gün zaten varsa yerine yazar.
  Kayitlar bulteniKaydet(GunlukBulten b) =>
      copyWith(arsiv: {...arsiv, b.anahtar: b});

  Map<String, Object?> toJson() => {
    'surum': surum,
    'kurBulteni': kurBulteni?.toJson(),
    'duyurular': [for (final d in duyurular) d.toJson()],
    'takipListesi': [for (final t in takipListesi) t.toJson()],
    'arsiv': {for (final e in arsiv.entries) e.key: e.value.toJson()},
    'sonYedek': sonYedek?.toJson(),
  };

  /// Belgeyi okur. Bölümler birbirinden bağımsız okunur: bozuk bir bölüm
  /// (ya da bozuk tek bir kayıt) atlanır, diğerleri kaybolmaz.
  /// Sürüm alanı olmayan belge, kur önbelleğinin ilk biçimidir (sürüm 0);
  /// onda yalnız `kurBulteni` vardı ve aynen okunur.
  factory Kayitlar.fromJson(Map<String, Object?> j) {
    final s = j['surum'];
    if (s is num && s > surum) {
      throw FormatException(
        'Bu kayıt uygulamanın daha yeni bir sürümüyle yapılmış ($s)',
      );
    }
    final kb = j['kurBulteni'];
    final sy = j['sonYedek'];
    return Kayitlar(
      kurBulteni: kb is Map<String, Object?>
          ? _dene(() => KurBulteni.fromJson(kb))
          : null,
      duyurular: _liste(j['duyurular'], Duyuru.fromJson),
      takipListesi: _liste(j['takipListesi'], TakipKalemi.fromJson),
      arsiv: _arsivOku(j['arsiv']),
      sonYedek: sy is Map<String, Object?>
          ? _dene(() => YedekBilgisi.fromJson(sy))
          : null,
    );
  }
}

/// Bir günün arşiv anahtarı: "YYYY-AA-GG".
String gunAnahtari(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? _anOku(Object? v) => v is String ? DateTime.tryParse(v) : null;

T? _dene<T extends Object>(T Function() f) {
  try {
    return f();
  } on Object {
    return null;
  }
}

List<T> _liste<T extends Object>(
  Object? v,
  T Function(Map<String, Object?>) oku,
) {
  final sonuc = <T>[];
  if (v is! List) return sonuc;
  for (final e in v) {
    if (e is! Map<String, Object?>) continue;
    final t = _dene(() => oku(e));
    if (t != null) sonuc.add(t);
  }
  return sonuc;
}

Map<String, GunlukBulten> _arsivOku(Object? v) {
  final sonuc = <String, GunlukBulten>{};
  if (v is! Map<String, Object?>) return sonuc;
  for (final e in v.entries) {
    final m = e.value;
    if (m is! Map<String, Object?>) continue;
    final b = _dene(() => GunlukBulten.fromJson(m));
    // Anahtar her zaman bültenin kendi gününden üretilir.
    if (b != null) sonuc[b.anahtar] = b;
  }
  return sonuc;
}
