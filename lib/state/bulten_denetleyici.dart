import 'package:flutter/foundation.dart';

import '../data/kayit_deposu.dart';
import '../domain/bulten.dart';
import '../domain/kayit.dart';
import '../domain/kur.dart';

/// Günlük bülten arşivini tutar. Kayıt yalnız kayıt deposunun tek yazma
/// kapısından ([KayitDeposu.degistir]) geçer.
class BultenDenetleyici extends ChangeNotifier {
  BultenDenetleyici({required this.kayitlar, DateTime Function()? saat})
    : _saat = saat ?? DateTime.now;

  final KayitDeposu kayitlar;
  final DateTime Function() _saat;
  bool kaydediliyor = false;

  /// Arşivdeki günler, en yenisi başta.
  List<GunlukBulten> get arsiv => arsivSirali(kayitlar.kayitlar.arsiv);

  /// Bugünün (Türkiye takvimi) kaydı; henüz kaydedilmediyse null.
  GunlukBulten? get bugunku =>
      kayitlar.kayitlar.arsiv[gunAnahtari(istanbulGunu(_saat()))];

  /// Bugünden önceki en yeni kayıt.
  GunlukBulten? get oncekiKayit {
    final bugun = istanbulGunu(_saat());
    for (final b in arsiv) {
      if (b.gun.isBefore(bugun)) return b;
    }
    return null;
  }

  Future<void> yukle() async {
    await kayitlar.yukle();
    notifyListeners();
  }

  /// O anki kurları, duyuruları ve notu bugünün kaydı olarak arşive yazar.
  /// Bugün zaten kaydedildiyse kayıt güncellenir.
  Future<GunlukBulten> kaydet({
    required KurBulteni? kurBulteni,
    required List<Duyuru> duyurular,
    required String not,
  }) async {
    kaydediliyor = true;
    notifyListeners();
    try {
      final b = bultenHazirla(
        simdi: _saat(),
        kurBulteni: kurBulteni,
        duyurular: duyurular,
        not: not,
      );
      await kayitlar.degistir((k) => k.bulteniKaydet(b));
      return b;
    } finally {
      kaydediliyor = false;
      notifyListeners();
    }
  }
}
