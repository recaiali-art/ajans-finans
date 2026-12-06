import 'package:flutter/foundation.dart';

import '../data/kayit_deposu.dart';
import '../domain/kur.dart';
import '../sources/kaynak_hatasi.dart';
import '../sources/tcmb.dart';

/// Kur bülteninin durumunu tutar: son kayıtlı bülten, yenileme ve son hata.
/// İnternet yoksa son kayıtlı bülten kendi tarihiyle kalır.
class KurDenetleyici extends ChangeNotifier {
  KurDenetleyici({required this.kayitlar, required this.kaynak});

  final KayitDeposu kayitlar;
  final TcmbKaynagi kaynak;

  KurBulteni? bulten;
  HataTuru? sonHata;
  bool yukleniyor = false;

  Future<void> yukle() async {
    await kayitlar.yukle();
    bulten = kayitlar.kayitlar.kurBulteni;
    notifyListeners();
  }

  Future<void> yenile() async {
    if (yukleniyor) return;
    yukleniyor = true;
    notifyListeners();
    try {
      final yeni = await kaynak.getir();
      bulten = yeni;
      sonHata = null;
      await kayitlar.degistir((k) => k.copyWith(kurBulteni: yeni));
    } on KaynakHatasi catch (e) {
      sonHata = e.tur; // Eski bülten yerinde kalır.
    } finally {
      yukleniyor = false;
      notifyListeners();
    }
  }
}
