// Türkçe tarih ve sayı biçimleri. Flutter'a bağlı değildir, birim testi vardır.

const ayAdlari = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

const gunAdlari = [
  'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar',
];

/// "6 Aralık Pazar"
String uzunTarih(DateTime d) =>
    '${d.day} ${ayAdlari[d.month - 1]} ${gunAdlari[d.weekday - 1]}';

/// "06.12 15:30"
String kisaZaman(DateTime d) =>
    '${_iki(d.day)}.${_iki(d.month)} ${_iki(d.hour)}:${_iki(d.minute)}';

/// Saatsiz gün: "05.12". TCMB bülteninde saat yoktur.
String bultenGunuYazi(DateTime d) => '${_iki(d.day)}.${_iki(d.month)}';

/// Türkçe ondalık sayı: 10021.456 → "10.021,46".
String sayi(num? x, {int basamak = 2}) {
  if (x == null) return '—';
  final negatif = x < 0;
  final parcalar = x.abs().toStringAsFixed(basamak).split('.');
  final tam = parcalar[0];
  final grup = StringBuffer();
  for (var i = 0; i < tam.length; i++) {
    if (i > 0 && (tam.length - i) % 3 == 0) grup.write('.');
    grup.write(tam[i]);
  }
  final kesir = parcalar.length > 1 ? ',${parcalar[1]}' : '';
  return '${negatif ? '−' : ''}$grup$kesir';
}

/// Yüzde değişim: 0.34 → "+%0,34", -0.8 → "−%0,80".
String yuzde(num? x) {
  if (x == null) return '—';
  final isaret = x > 0 ? '+' : (x < 0 ? '−' : '');
  return '$isaret%${sayi(x.abs())}';
}

String _iki(int n) => n.toString().padLeft(2, '0');

/// Türkiye saati (UTC+3, 2016'dan beri yaz saati yok). Kaynaklardan gelen
/// zamanlar UTC saklanır; ekranda bu fonksiyonla İstanbul saatine çevrilir.
/// Dönen değer UTC işaretli kalır ama alanları İstanbul saatini gösterir.
DateTime istanbulSaati(DateTime d) => d.toUtc().add(const Duration(hours: 3));

/// Arşiv rozetinde ayın kısa adı: "ARA".
const ayKisaAdlari = [
  'OCA', 'ŞUB', 'MAR', 'NİS', 'MAY', 'HAZ',
  'TEM', 'AĞU', 'EYL', 'EKİ', 'KAS', 'ARA',
];

/// "7 Aralık 2026, Pazartesi"
String tamTarih(DateTime d) =>
    '${d.day} ${ayAdlari[d.month - 1]} ${d.year}, ${gunAdlari[d.weekday - 1]}';

/// "7 Aralık, Pazartesi"
String gunBasligi(DateTime d) =>
    '${d.day} ${ayAdlari[d.month - 1]}, ${gunAdlari[d.weekday - 1]}';

/// "Aralık 2026"
String ayYil(DateTime d) => '${ayAdlari[d.month - 1]} ${d.year}';

/// İki haneli gün: "07".
String gunIki(DateTime d) => _iki(d.day);

/// Yalnız saat: "12:40".
String saatYazi(DateTime d) => '${_iki(d.hour)}:${_iki(d.minute)}';

/// "03.12.2026 22:00"
String tamZaman(DateTime d) =>
    '${_iki(d.day)}.${_iki(d.month)}.${d.year} ${_iki(d.hour)}:${_iki(d.minute)}';
