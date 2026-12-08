import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Uygulamanın bütün kalıcı verisi tek bir JSON belgesidir (AGENTS.md).
abstract class Depo {
  Future<Map<String, Object?>> oku();
  Future<void> yaz(Map<String, Object?> veri);
}

/// Cihazda uygulama klasöründeki JSON dosyası; varsayılan `ajans_finans.json`.
/// Geri yüklemeden önceki kopya da aynı klasörde ayrı bir dosyada durur.
class DosyaDepo implements Depo {
  DosyaDepo({
    Future<Directory> Function()? klasor,
    this.ad = 'ajans_finans.json',
  }) : _klasor = klasor ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _klasor;
  final String ad;

  Future<File> _dosya() async => File('${(await _klasor()).path}/$ad');

  @override
  Future<Map<String, Object?>> oku() async {
    final f = await _dosya();
    if (!f.existsSync()) return {};
    try {
      final v = jsonDecode(await f.readAsString());
      return v is Map<String, Object?> ? v : {};
    } on FormatException {
      // Bozuk dosya silinmez: yanına kopyası alınır, uygulama boş başlar.
      await f.copy('${f.path}.bozuk');
      return {};
    }
  }

  @override
  Future<void> yaz(Map<String, Object?> veri) async {
    final f = await _dosya();
    // Önce geçici dosyaya yaz, sonra yerine taşı: yarım kalan yazma veriyi bozmasın.
    final gecici = File('${f.path}.tmp');
    await gecici.writeAsString(jsonEncode(veri), flush: true);
    await gecici.rename(f.path);
  }
}

/// Testler için bellekte duran depo.
class BellekDepo implements Depo {
  BellekDepo([Map<String, Object?>? ilk]) : veri = {...?ilk};

  Map<String, Object?> veri;

  @override
  Future<Map<String, Object?>> oku() async =>
      jsonDecode(jsonEncode(veri)) as Map<String, Object?>;

  @override
  Future<void> yaz(Map<String, Object?> v) async =>
      veri = jsonDecode(jsonEncode(v)) as Map<String, Object?>;
}
