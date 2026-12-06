import 'package:flutter/foundation.dart';

import '../data/depo.dart';
import '../domain/kur.dart';
import '../sources/kaynak_hatasi.dart';
import '../sources/tcmb.dart';

/// Kur bülteninin durumunu tutar: son kayıtlı bülten, yenileme ve son hata.
/// İnternet yoksa son kayıtlı bülten kendi tarihiyle kalır.
class KurDenetleyici extends ChangeNotifier {
  KurDenetleyici({required this.depo, required this.kaynak});

  final Depo depo;
  final TcmbKaynagi kaynak;

  static const anahtar = 'kurBulteni';

  KurBulteni? bulten;
  HataTuru? sonHata;
  bool yukleniyor = false;

  Future<void> yukle() async {
    final v = await depo.oku();
    final j = v[anahtar];
    if (j is Map<String, Object?>) {
      try {
        bulten = KurBulteni.fromJson(j);
      } on Object {
        bulten = null; // Okunamayan eski kayıt yok sayılır.
      }
    }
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
      final v = await depo.oku();
      v[anahtar] = yeni.toJson();
      await depo.yaz(v);
    } on KaynakHatasi catch (e) {
      sonHata = e.tur; // Eski bülten yerinde kalır.
    } finally {
      yukleniyor = false;
      notifyListeners();
    }
  }
}
