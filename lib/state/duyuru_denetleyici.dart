import 'package:flutter/foundation.dart';

import '../data/kayit_deposu.dart';
import '../domain/duyuru.dart';
import '../domain/kayit.dart';
import '../sources/duyuru_besleme.dart';
import '../sources/kaynak_hatasi.dart';

/// Duyuruların durumunu tutar: kayıtlı liste, yenileme ve kaynak başına son
/// hata. Bir kaynak indirilemezse onun eski duyuruları tarihleriyle kalır.
class DuyuruDenetleyici extends ChangeNotifier {
  DuyuruDenetleyici({
    required this.kayitlar,
    required this.besleme,
    this.kaynaklar = DuyuruKaynagi.values,
  });

  final KayitDeposu kayitlar;
  final DuyuruBeslemesi besleme;
  final List<DuyuruKaynagi> kaynaklar;

  List<Duyuru> duyurular = const [];

  /// Son yenilemede indirilemeyen kaynaklar ve nedenleri.
  Map<DuyuruKaynagi, HataTuru> hatalar = const {};
  bool yukleniyor = false;

  Future<void> yukle() async {
    await kayitlar.yukle();
    duyurular = kayitlar.kayitlar.duyurular;
    notifyListeners();
  }

  Future<void> yenile() async {
    if (yukleniyor) return;
    yukleniyor = true;
    notifyListeners();
    final yeni = <DuyuruKaynagi, List<Duyuru>>{};
    final yeniHatalar = <DuyuruKaynagi, HataTuru>{};
    try {
      await Future.wait([
        for (final k in kaynaklar)
          besleme
              .getir(k)
              .then((l) => yeni[k] = l)
              .catchError((Object e) {
                yeniHatalar[k] = e is KaynakHatasi ? e.tur : HataTuru.bicim;
                return const <Duyuru>[];
              }),
      ]);
      hatalar = yeniHatalar;
      if (yeni.isNotEmpty) {
        await kayitlar.degistir(
          (k) => k.copyWith(
            duyurular: duyurulariBirlestir(k.duyurular, yeni),
          ),
        );
        duyurular = kayitlar.kayitlar.duyurular;
      }
    } finally {
      yukleniyor = false;
      notifyListeners();
    }
  }

  /// Bütün kaynakların en son başarılı kontrol anı.
  DateTime? get sonKontrolAni {
    DateTime? en;
    for (final k in kaynaklar) {
      final t = sonKontrol(duyurular, k);
      if (t != null && (en == null || t.isAfter(en))) en = t;
    }
    return en;
  }
}
