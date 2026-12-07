import 'package:flutter/foundation.dart';

import '../data/kayit_deposu.dart';
import '../domain/kayit.dart';
import '../domain/takip.dart';

/// Takip listesini tutar. Bütün değişiklikler kayıt deposunun tek yazma
/// kapısından ([KayitDeposu.degistir]) geçer.
class TakipDenetleyici extends ChangeNotifier {
  TakipDenetleyici({required this.kayitlar, DateTime Function()? saat})
    : _saat = saat ?? DateTime.now;

  final KayitDeposu kayitlar;
  final DateTime Function() _saat;
  int _sayac = 0;

  /// Listenin ekrandaki sırası.
  List<TakipKalemi> get liste => kayitlar.kayitlar.takipListesi;

  Future<void> yukle() async {
    await kayitlar.yukle();
    notifyListeners();
  }

  String _yeniId() => '${_saat().microsecondsSinceEpoch}-${_sayac++}';

  /// Kur kalemi ekler. Sorun varsa ekler yerine hatayı döndürür.
  Future<TakipHatasi?> kurEkle(String? kod, {String not = ''}) async {
    final (k, h) = kurKalemiOlustur(
      liste: liste,
      kod: kod,
      not: not,
      id: _yeniId(),
      simdi: _saat(),
    );
    if (k == null) return h;
    await _degistir((l) => takipEkle(l, k));
    return null;
  }

  /// Kendi kalemini (fiyatsız) ekler.
  Future<TakipHatasi?> serbestEkle({
    required String ad,
    String not = '',
    String baglanti = '',
  }) async {
    final (k, h) = serbestKalemOlustur(
      ad: ad,
      not: not,
      baglanti: baglanti,
      id: _yeniId(),
      simdi: _saat(),
    );
    if (k == null) return h;
    await _degistir((l) => takipEkle(l, k));
    return null;
  }

  /// Kalemi siler; "Geri al" için silinen kalemi ve yerini döndürür.
  Future<(TakipKalemi, int)?> sil(String id) async {
    final sira = liste.indexWhere((k) => k.id == id);
    if (sira < 0) return null;
    final kalem = liste[sira];
    await _degistir((l) => takipSil(l, id));
    return (kalem, sira);
  }

  Future<void> geriKoy(TakipKalemi k, int sira) =>
      _degistir((l) => takipGeriKoy(l, k, sira));

  Future<void> tasi(int eski, int yeni) =>
      _degistir((l) => takipTasi(l, eski, yeni));

  Future<void> _degistir(
    List<TakipKalemi> Function(List<TakipKalemi>) f,
  ) async {
    await kayitlar.degistir((k) => k.copyWith(takipListesi: f(k.takipListesi)));
    notifyListeners();
  }
}
