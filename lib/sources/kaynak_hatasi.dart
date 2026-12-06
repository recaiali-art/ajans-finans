/// Kaynaktan veri alınamadığında nedenin sade sınıfı. Ekranda kullanıcıya
/// gösterilecek kısa açıklamayı taşır; teknik ayrıntı (adres, anahtar) taşımaz.
enum HataTuru {
  baglanti('İnternet bağlantısı yok ya da kaynağa ulaşılamadı.'),
  zamanAsimi('Kaynak zamanında yanıt vermedi.'),
  sunucu('Kaynak şu an hata veriyor.'),
  bicim('Kaynaktan gelen dosya beklenen biçimde değil.');

  const HataTuru(this.aciklama);
  final String aciklama;
}

class KaynakHatasi implements Exception {
  const KaynakHatasi(this.tur, {this.httpKodu});

  final HataTuru tur;
  final int? httpKodu;

  @override
  String toString() =>
      'KaynakHatasi(${tur.name}${httpKodu == null ? '' : ', $httpKodu'})';
}
