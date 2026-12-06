import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../domain/kur.dart';
import 'kaynak_hatasi.dart';

const tcmbKurAdresi = 'https://www.tcmb.gov.tr/kurlar/today.xml';

/// TCMB gösterge kurlarını indirir ve okur. Hata olursa [KaynakHatasi]
/// fırlatır.
class TcmbKaynagi {
  TcmbKaynagi({http.Client? istemci, DateTime Function()? saat})
    : _istemci = istemci ?? http.Client(),
      _saat = saat ?? DateTime.now;

  final http.Client _istemci;
  final DateTime Function() _saat;

  static const zamanAsimi = Duration(seconds: 12);
  static const enFazlaBoyut = 2 * 1024 * 1024;

  Future<KurBulteni> getir() async {
    final http.Response yanit;
    try {
      yanit = await _istemci
          .get(
            Uri.parse(tcmbKurAdresi),
            headers: {'Accept': 'application/xml, text/xml'},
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
      final metin = utf8.decode(yanit.bodyBytes, allowMalformed: true);
      return tcmbBulteniOku(metin, alindi: _saat());
    } on FormatException {
      throw const KaynakHatasi(HataTuru.bicim);
    }
  }
}
