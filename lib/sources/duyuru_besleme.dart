import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../domain/duyuru.dart';
import '../domain/kayit.dart';
import 'kaynak_hatasi.dart';

/// Merkez bankası duyuru beslemelerini indirir ve okur. TCMB Atom, FED ve ECB
/// RSS 2.0 verir. Hata olursa [KaynakHatasi] fırlatır.
class DuyuruBeslemesi {
  DuyuruBeslemesi({http.Client? istemci, DateTime Function()? saat})
    : _istemci = istemci ?? http.Client(),
      _saat = saat ?? DateTime.now;

  final http.Client _istemci;
  final DateTime Function() _saat;

  static const zamanAsimi = Duration(seconds: 12);
  static const enFazlaBoyut = 2 * 1024 * 1024;

  Future<List<Duyuru>> getir(DuyuruKaynagi kaynak) async {
    final http.Response yanit;
    try {
      yanit = await _istemci
          .get(
            Uri.parse(kaynak.adres),
            headers: {
              'Accept':
                  'application/atom+xml, application/rss+xml, application/xml, text/xml, text/html',
            },
          )
          .timeout(zamanAsimi);
    } on TimeoutException {
      throw const KaynakHatasi(HataTuru.zamanAsimi);
    } on SocketException {
      throw const KaynakHatasi(HataTuru.baglanti);
    } on http.ClientException {
      throw const KaynakHatasi(HataTuru.baglanti);
    } on HandshakeException {
      throw const KaynakHatasi(HataTuru.baglanti);
    }
    if (yanit.statusCode != 200) {
      throw KaynakHatasi(HataTuru.sunucu, httpKodu: yanit.statusCode);
    }
    if (yanit.bodyBytes.length > enFazlaBoyut) {
      throw const KaynakHatasi(HataTuru.bicim);
    }
    try {
      // TCMB dosyayı "text/html" diye gönderir; içerik yine de UTF-8 XML'dir.
      final metin = utf8.decode(yanit.bodyBytes, allowMalformed: true);
      return beslemeOku(metin, kaynak, alindi: _saat());
    } on FormatException {
      throw const KaynakHatasi(HataTuru.bicim);
    }
  }
}

/// Besleme metnini duyurulara çevirir. Atom (`<entry>`) ve RSS (`<item>`)
/// ikisini de okur. Başlığı ya da güvenli bağlantısı olmayan kayıt atlanır.
/// Hiç kayıt yoksa ya da metin XML değilse [FormatException].
List<Duyuru> beslemeOku(
  String metin,
  DuyuruKaynagi kaynak, {
  required DateTime alindi,
}) {
  final XmlDocument belge;
  try {
    belge = XmlDocument.parse(metin);
  } on XmlException catch (e) {
    throw FormatException('Besleme okunamadı: ${e.message}');
  }
  final kok = belge.rootElement;
  final atom = kok.name.local == 'feed';
  final kayitlar = atom
      ? kok.findAllElements('entry')
      : kok.findAllElements('item');
  final sonuc = <Duyuru>[];
  for (final k in kayitlar) {
    final baslik = _tekSatir(_metin(k, 'title'));
    final ham = atom ? _atomBaglanti(k) : _metin(k, 'link');
    final baglanti = ham == null ? null : guvenliBaglanti(ham, kaynak);
    if (baslik.isEmpty || baglanti == null) continue;
    final zaman = atom
        ? tcmbZamaniOku(_metin(k, 'published'))
        : rssZamaniOku(_metin(k, 'pubDate'));
    sonuc.add(
      Duyuru(
        baslik: baslik,
        baglanti: baglanti,
        bilgi: KaynakBilgisi(
          kaynak: kaynak.kisaAd,
          yayin: zaman,
          alindi: alindi.toUtc(),
        ),
      ),
    );
  }
  if (sonuc.isEmpty) {
    throw const FormatException('Beslemede duyuru bulunamadı');
  }
  return sonuc;
}

String _metin(XmlElement e, String ad) {
  final c = e.getElement(ad);
  return c == null ? '' : c.innerText.trim();
}

String _tekSatir(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

String? _atomBaglanti(XmlElement e) {
  String? ilk;
  for (final l in e.findElements('link')) {
    final href = l.getAttribute('href');
    if (href == null) continue;
    final rel = l.getAttribute('rel') ?? 'alternate';
    if (rel == 'alternate') return href;
    ilk ??= href;
  }
  return ilk;
}

const _trAylar = {
  'oca': 1, 'şub': 2, 'sub': 2, 'mar': 3, 'nis': 4, 'may': 5, 'haz': 6,
  'tem': 7, 'ağu': 8, 'agu': 8, 'eyl': 9, 'eki': 10, 'kas': 11, 'ara': 12,
};

const _enAylar = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};

/// TCMB beslemesindeki zaman: "26 Kas 2026 18:27:14", İstanbul saati, saat
/// dilimi yazmaz. UTC'ye çevrilir. Okunamazsa null ("zaman bilinmiyor").
/// "00:00:00" saatin verilmediği anlamına gelir; ekranda yalnız gün yazılır.
DateTime? tcmbZamaniOku(String s) {
  final m = RegExp(
    r'^(\d{1,2})\s+(\S+)\s+(\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
  ).firstMatch(s.trim());
  if (m == null) return null;
  final ay = _trAylar[m.group(2)!.toLowerCase().substring(0, 3)];
  if (ay == null) return null;
  final yerel = DateTime.utc(
    int.parse(m.group(3)!),
    ay,
    int.parse(m.group(1)!),
    int.parse(m.group(4) ?? '0'),
    int.parse(m.group(5) ?? '0'),
    int.parse(m.group(6) ?? '0'),
  );
  return yerel.subtract(const Duration(hours: 3));
}

/// RSS zamanı (RFC 822): "Tue, 24 Nov 2026 19:00:00 GMT" ya da
/// "Fri, 04 Dec 2026 14:00:00 +0100". UTC'ye çevrilir; okunamazsa null.
DateTime? rssZamaniOku(String s) {
  final m = RegExp(
    r'(\d{1,2})\s+([A-Za-z]{3})[A-Za-z]*\s+(\d{4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([A-Za-z]+|[+-]\d{4})?',
  ).firstMatch(s);
  if (m == null) return null;
  final ay = _enAylar[m.group(2)!.toLowerCase()];
  if (ay == null) return null;
  final t = DateTime.utc(
    int.parse(m.group(3)!),
    ay,
    int.parse(m.group(1)!),
    int.parse(m.group(4)!),
    int.parse(m.group(5)!),
    int.parse(m.group(6) ?? '0'),
  );
  final fark = _dilimFarki(m.group(7));
  if (fark == null) return null;
  return t.subtract(fark);
}

Duration? _dilimFarki(String? d) {
  if (d == null) return Duration.zero;
  final s = d.toUpperCase();
  if (s.startsWith('+') || s.startsWith('-')) {
    final saat = int.parse(s.substring(1, 3));
    final dk = int.parse(s.substring(3, 5));
    final f = Duration(hours: saat, minutes: dk);
    return s.startsWith('-') ? -f : f;
  }
  const adlar = {
    'GMT': 0, 'UT': 0, 'UTC': 0, 'Z': 0,
    'EST': -5, 'EDT': -4, 'CST': -6, 'CDT': -5,
    'MST': -7, 'MDT': -6, 'PST': -8, 'PDT': -7,
  };
  final h = adlar[s];
  return h == null ? null : Duration(hours: h);
}
