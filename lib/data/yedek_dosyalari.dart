import 'package:flutter/services.dart';

/// Yedek dosyasını telefonun dosyalarına yazıp okuyan kapı. Klasörü kişi
/// seçer; uygulama dosya izni istemez.
abstract class YedekDosyalari {
  /// Android'in "Kaydet" penceresini açar. Kaydedildiyse true, kişi
  /// vazgeçtiyse false döner.
  Future<bool> kaydet(String ad, String metin);

  /// Android'in dosya seçme penceresini açar. Seçilen dosyanın metnini,
  /// vazgeçildiyse null döndürür.
  Future<String?> ac();
}

/// Android'in kendi pencereleri (Storage Access Framework). Yeni paket
/// gerekmez; karşılığı `MainActivity.kt` içinde.
class AndroidYedekDosyalari implements YedekDosyalari {
  static const _kanal = MethodChannel('ajans_finans/yedek');

  @override
  Future<bool> kaydet(String ad, String metin) async =>
      await _kanal.invokeMethod<bool>('kaydet', {'ad': ad, 'metin': metin}) ??
      false;

  @override
  Future<String?> ac() => _kanal.invokeMethod<String>('ac');
}
