import 'dart:async';

import '../domain/kayit.dart';
import 'depo.dart';

/// Bütün kayıtların tek giriş kapısı. Denetleyiciler veriyi buradan okur ve
/// yalnız [degistir] ile yazar; yazmalar sırayla yapılır, biri ötekini ezmez.
class KayitDeposu {
  KayitDeposu(this._depo);

  final Depo _depo;

  Kayitlar _kayitlar = const Kayitlar();
  Future<void>? _yukleme;
  Future<void> _sira = Future.value();

  /// Kayıt, uygulamanın daha yeni bir sürümüyle yapılmışsa true. O durumda
  /// dosyaya yazılmaz; veri kaybolmasın diye eski uygulama yalnız okur.
  bool yazilamaz = false;

  /// Şu anki kayıtlar. [yukle] çağrılmadan önce boştur.
  Kayitlar get kayitlar => _kayitlar;

  /// Dosyayı bir kez okur; tekrar çağrılırsa aynı okumayı bekler.
  Future<void> yukle() => _yukleme ??= _oku();

  Future<void> _oku() async {
    final ham = await _depo.oku();
    try {
      _kayitlar = Kayitlar.fromJson(ham);
    } on FormatException {
      _kayitlar = const Kayitlar();
      yazilamaz = true;
    }
  }

  /// Kayıtları değiştirir ve dosyaya yazar. Değişiklik bellekte hemen
  /// görünür; yazma sıraya girer.
  Future<void> degistir(Kayitlar Function(Kayitlar) f) async {
    await yukle();
    final onceki = _sira;
    final bitti = Completer<void>();
    _sira = bitti.future;
    try {
      await onceki;
      _kayitlar = f(_kayitlar);
      if (!yazilamaz) await _depo.yaz(_kayitlar.toJson());
    } finally {
      bitti.complete();
    }
  }
}
