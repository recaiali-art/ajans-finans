import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/kur.dart';
import '../theme.dart';

/// Kutunun zemini. Tuvalde ilk kutu vurgu (lime), ikincisi koyu gri,
/// diğerleri beyazdır. Renk bir anlam taşımaz; yalnız sıradır.
enum KutuZemini { vurgu, koyu, acik }

/// Özet ekranındaki tek kur kutusu (tuval: "Kontrol merkezi — mobil" ve
/// "Kur kutusu — durumlar"). Üstte kod ve durum, ortada büyük TCMB satış,
/// altta alış ve bülten tarihi.
class KurKutusu extends StatelessWidget {
  const KurKutusu({
    super.key,
    required this.kod,
    required this.kur,
    required this.bultenGunu,
    required this.durum,
    this.zemin = KutuZemini.acik,
  });

  final String kod;

  /// Bültende bu kur yoksa null.
  final Kur? kur;
  final DateTime bultenGunu;
  final KurDurumu durum;
  final KutuZemini zemin;

  @override
  Widget build(BuildContext context) {
    final deger = kutuDegeri(kur);
    final eski = durum == KurDurumu.eski;
    final veriYok = deger == null;

    final (Color bg, Color fg, Color fg2) = switch (zemin) {
      KutuZemini.vurgu => (Af.lime, Af.ink, Af.ink),
      KutuZemini.koyu => (Af.graphite, Colors.white, Af.onGraphite),
      KutuZemini.acik => (Af.card, Af.ink, Af.label),
    };
    // Eski ya da eksik veride kutu sakin beyaz olur; vurgu rengi
    // "her şey yolunda" gibi okunmasın.
    final sakin = eski || veriYok;
    final zeminRengi = sakin ? Af.card : bg;
    final buyukRenk = sakin ? Af.text2 : (zemin == KutuZemini.acik ? Af.ink : fg);
    final etiketRengi = eski ? Af.warnText : (sakin ? Af.label : fg2);
    final altRengi = sakin ? Af.label : fg2;

    final tarih = bultenGunuYazi(bultenGunu);
    final durumYazi = veriYok ? 'veri yok' : durumEtiketi(durum);
    final alt = veriYok
        ? 'Bültende bu kur boş geldi'
        : 'Alış ${sayi(kur?.alis, basamak: kurBasamak)} · TCMB $tarih';
    final buyuk = sayi(deger, basamak: kurBasamak);

    const kucuk = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      fontFeatures: Af.tabular,
    );

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: veriYok
          ? '$kod, veri yok. $alt.'
          : '$kod satış $buyuk, alış ${sayi(kur?.alis, basamak: kurBasamak)}, '
              'TCMB $tarih, $durumYazi',
      child: Container(
        key: ValueKey('kur-$kod'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: zeminRengi,
          borderRadius: BorderRadius.circular(Af.radiusSmall),
          border: eski ? Border.all(color: Af.warnLine, width: 2) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$kod · $durumYazi', style: kucuk.copyWith(color: etiketRengi)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                buyuk,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: Af.display,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: buyukRenk,
                  fontFeatures: Af.tabular,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(alt, style: kucuk.copyWith(color: altRengi)),
          ],
        ),
      ),
    );
  }
}

/// Kutudaki durum yazısı.
String durumEtiketi(KurDurumu d) => switch (d) {
  KurDurumu.guncel => 'güncel',
  KurDurumu.gecikmeli => 'bugünkü bekleniyor',
  KurDurumu.eski => 'eski bülten',
};
