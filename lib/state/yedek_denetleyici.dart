import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/depo.dart';
import '../data/kayit_deposu.dart';
import '../data/yedek_dosyalari.dart';
import '../domain/kayit.dart';
import '../domain/yedek.dart';

/// Dışa aktarmanın sonucu.
enum DisaAktarma { kaydedildi, vazgecildi, hata }

/// Yedeği dışa aktarır ve geri yükler. Yazmalar kayıt deposunun tek yazma
/// kapısından ([KayitDeposu.degistir]) geçer.
class YedekDenetleyici extends ChangeNotifier {
  YedekDenetleyici({
    required this.kayitlar,
    required this.dosyalar,
    required this.oncekiKopya,
    required this.yenile,
    DateTime Function()? saat,
  }) : _saat = saat ?? DateTime.now;

  final KayitDeposu kayitlar;
  final YedekDosyalari dosyalar;

  /// Geri yüklemeden hemen önceki verinin kopyası ("Geri al" için).
  final Depo oncekiKopya;

  /// Geri yüklemeden sonra diğer ekranların yeni veriyi okuması için.
  final Future<void> Function() yenile;
  final DateTime Function() _saat;

  bool calisiyor = false;

  Kayitlar get simdiki => kayitlar.kayitlar;

  Future<void> yukle() async {
    await kayitlar.yukle();
    notifyListeners();
  }

  Future<T> _calis<T>(Future<T> Function() f) async {
    calisiyor = true;
    notifyListeners();
    try {
      return await f();
    } finally {
      calisiyor = false;
      notifyListeners();
    }
  }

  /// Yedek dosyasını hazırlar ve Android'in "Kaydet" penceresini açar.
  Future<DisaAktarma> disaAktar() => _calis(() async {
    await kayitlar.yukle();
    final simdi = _saat();
    final ad = yedekDosyaAdi(simdi);
    try {
      final tamam = await dosyalar.kaydet(ad, yedekMetni(simdiki, simdi));
      if (!tamam) return DisaAktarma.vazgecildi;
    } on PlatformException {
      return DisaAktarma.hata;
    }
    await kayitlar.degistir(
      (k) => k.copyWith(
        sonYedek: YedekBilgisi(alindi: simdi, dosyaAdi: ad),
      ),
    );
    return DisaAktarma.kaydedildi;
  });

  /// Dosya seçme penceresini açar ve seçilen yedeği okur. Vazgeçilirse
  /// ikisi de null döner. Bu adımda veriye dokunulmaz.
  Future<(Yedek?, YedekHatasi?)> dosyaSec() => _calis(() async {
    await kayitlar.yukle();
    final String? metin;
    try {
      metin = await dosyalar.ac();
    } on PlatformException {
      return (null, YedekHatasi.bozuk);
    }
    if (metin == null) return (null, null);
    return yedekOku(metin);
  });

  /// Onaydan sonra yedeği geri yükler. Önce şu anki veri kopyalanır.
  Future<void> geriYukle(Yedek yedek) => _calis(() async {
    await kayitlar.yukle();
    await oncekiKopya.yaz(simdiki.toJson());
    await kayitlar.degistir((k) => geriYuklenecek(k, yedek.kayitlar));
    await yenile();
  });

  /// Son geri yüklemeyi geri alır: kopyadaki veriyi yerine koyar.
  Future<bool> geriAl() => _calis(() async {
    final ham = await oncekiKopya.oku();
    if (ham.isEmpty) return false;
    final Kayitlar onceki;
    try {
      onceki = Kayitlar.fromJson(ham);
    } on FormatException {
      return false;
    }
    await kayitlar.degistir((k) => geriYuklenecek(k, onceki));
    await yenile();
    return true;
  });
}
