import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/kur.dart';
import '../../domain/takip.dart';
import '../../state/bulten_denetleyici.dart';
import '../../state/duyuru_denetleyici.dart';
import '../../state/kur_denetleyici.dart';
import '../../state/takip_denetleyici.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/duyuru_karti.dart';
import '../widgets/kur_kutusu.dart';
import '../widgets/takip_satiri.dart';
import 'takip_ekle.dart';
import 'takip_listem_ekrani.dart';

/// Özet sekmesi (tuval: "Kontrol merkezi — mobil"). Kurlar TCMB'den,
/// duyurular TCMB, FED ve ECB beslemelerinden gelir. Aşağı çekince ikisi de
/// yenilenir.
class OzetTab extends StatelessWidget {
  const OzetTab({
    super.key,
    required this.kurlar,
    required this.takip,
    required this.duyurular,
    required this.onTakipAc,
    required this.onDuyurularAc,
    required this.bulten,
    required this.onBultenAc,
    this.now,
  });

  final KurDenetleyici kurlar;
  final TakipDenetleyici takip;
  final DuyuruDenetleyici duyurular;
  final BultenDenetleyici bulten;

  /// Koyu bülten kartı: Bugünün gündemi ekranını açar.
  final VoidCallback onBultenAc;

  /// Duyurular kartındaki "Tümü": duyurular ekranını açar.
  final VoidCallback onDuyurularAc;

  /// "Tümü": takip listesi ekranını açar.
  final VoidCallback onTakipAc;

  /// Testlerde sabit tarih verilebilir.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = now ?? DateTime.now();
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: Af.ink,
        onRefresh: () => Future.wait([kurlar.yenile(), duyurular.yenile()]),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            _Header(subtitle: '${uzunTarih(today)} · İstanbul'),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: kurlar,
              builder: (context, _) => KurBolumu(kurlar: kurlar, simdi: today),
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: duyurular,
              builder: (context, _) =>
                  DuyuruOzetKarti(duyurular: duyurular, onTumu: onDuyurularAc),
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: Listenable.merge([takip, kurlar]),
              builder: (context, _) => TakipOzetKarti(
                takip: takip,
                kurlar: kurlar,
                simdi: today,
                onTumu: onTakipAc,
              ),
            ),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: bulten,
              builder: (context, _) =>
                  BultenOzetKarti(bulten: bulten, onAc: onBultenAc),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Döviz kurları" bölümü: başlık, kaynak satırı ve 2 sütunlu kur kutuları.
class KurBolumu extends StatelessWidget {
  const KurBolumu({super.key, required this.kurlar, required this.simdi});

  final KurDenetleyici kurlar;
  final DateTime simdi;

  @override
  Widget build(BuildContext context) {
    final b = kurlar.bulten;
    if (b == null) {
      final String metin;
      if (kurlar.yukleniyor) {
        metin = 'TCMB kurları alınıyor…';
      } else if (kurlar.sonHata != null) {
        metin =
            'Kurlar alınamadı. ${kurlar.sonHata!.aciklama} '
            'Yenilemek için ekranı aşağı çek.';
      } else {
        metin = 'Henüz kur alınmadı. Yenilemek için ekranı aşağı çek.';
      }
      return SectionCard(
        title: 'Döviz kurları',
        child: EmptyNote(icon: Icons.currency_exchange, text: metin),
      );
    }

    final durum = kurDurumu(b.tarih, simdi);
    final kutular = [
      for (var i = 0; i < ozetKurKodlari.length; i++)
        KurKutusu(
          kod: ozetKurKodlari[i],
          kur: b.kur(ozetKurKodlari[i]),
          bultenGunu: b.tarih,
          durum: durum,
          zemin: switch (i) {
            0 => KutuZemini.vurgu,
            1 => KutuZemini.koyu,
            _ => KutuZemini.acik,
          },
        ),
    ];

    final yaziStili = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Döviz kurları',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'TCMB satış · bülten ${bultenGunuYazi(b.tarih)}',
                style: yaziStili?.copyWith(fontFeatures: Af.tabular),
              ),
              if (kurlar.sonHata != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Yenilenemedi: ${kurlar.sonHata!.aciklama} '
                  'Son alınan bülten gösteriliyor.',
                  style: yaziStili?.copyWith(color: Af.warnText),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (var r = 0; r < kutular.length; r += 2) ...[
          if (r > 0) const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: kutular[r]),
                const SizedBox(width: 8),
                Expanded(
                  child: r + 1 < kutular.length
                      ? kutular[r + 1]
                      : const SizedBox(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Özet'teki "Takip listem" kartı: listenin en üstteki kalemleri ve "Tümü".
class TakipOzetKarti extends StatelessWidget {
  const TakipOzetKarti({
    super.key,
    required this.takip,
    required this.kurlar,
    required this.simdi,
    required this.onTumu,
  });

  final TakipDenetleyici takip;
  final KurDenetleyici kurlar;
  final DateTime simdi;
  final VoidCallback onTumu;

  @override
  Widget build(BuildContext context) {
    final liste = takip.liste;
    final gosterilen = liste.take(ozetteTakipSayisi).toList();
    return Container(
      decoration: BoxDecoration(
        color: Af.card,
        borderRadius: BorderRadius.circular(Af.radiusCard),
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 0, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Takip listem',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  key: const ValueKey('takip-tumu'),
                  onPressed: onTumu,
                  style: TextButton.styleFrom(
                    foregroundColor: Af.ink,
                    minimumSize: const Size(Af.touch, Af.touch),
                    textStyle: const TextStyle(
                      fontFamily: Af.body,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(
                    liste.length > ozetteTakipSayisi
                        ? 'Tümü (${liste.length})'
                        : 'Tümü',
                  ),
                ),
              ],
            ),
          ),
          if (liste.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: TakipBosKart(
                baslik: false,
                onEkle: () => takipEkleAc(context, takip),
              ),
            )
          else
            for (var i = 0; i < gosterilen.length; i++)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: i == gosterilen.length - 1
                          ? Colors.transparent
                          : Af.line,
                    ),
                  ),
                ),
                child: TakipSatiri(
                  kalem: gosterilen[i],
                  fiyat: takipFiyati(gosterilen[i], kurlar.bulten, simdi),
                  ilk: i == 0,
                  ozet: true,
                ),
              ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Af.ink,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.show_chart, color: Af.lime, size: 22),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Piyasa özeti',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// Özet'teki koyu "Bugünün gündemi" kartı (tuval: "Bülten ve arşiv —
/// durumlar"). Dokununca Bugünün gündemi ekranı açılır.
class BultenOzetKarti extends StatelessWidget {
  const BultenOzetKarti({super.key, required this.bulten, required this.onAc});

  final BultenDenetleyici bulten;
  final VoidCallback onAc;

  @override
  Widget build(BuildContext context) {
    final bugunku = bulten.bugunku;
    final onceki = bulten.oncekiKayit;
    final String baslik;
    final String alt;
    if (bugunku != null) {
      baslik = 'Bugünün gündemi kaydedildi';
      alt =
          "${kisaZaman(istanbulSaati(bugunku.kaydedildi))} · Arşiv'de duruyor";
    } else {
      baslik = 'Bugünün gündemi';
      alt = onceki == null
          ? 'Henüz kaydedilmedi'
          : 'Henüz kaydedilmedi · son kayıt ${bultenGunuYazi(onceki.gun)}';
    }
    return Semantics(
      button: true,
      label: '$baslik, $alt',
      excludeSemantics: true,
      child: Material(
        color: Af.ink,
        borderRadius: BorderRadius.circular(Af.radiusCard),
        child: InkWell(
          key: const ValueKey('bulten-ac'),
          borderRadius: BorderRadius.circular(Af.radiusCard),
          onTap: onAc,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        baslik,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        alt,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Af.text3,
                          fontFeatures: Af.tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (bugunku != null)
                  const Icon(Icons.check, color: Af.lime, size: 22)
                else
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Af.lime,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      'Aç',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Af.ink,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
