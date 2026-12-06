import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/kur.dart';
import '../../state/kur_denetleyici.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/kur_kutusu.dart';

/// Özet sekmesi (tuval: "Kontrol merkezi — mobil"). Kurlar TCMB'den gelir;
/// diğer bölümler sonraki maddelerde bağlanır. Aşağı çekince kurlar yenilenir.
class OzetTab extends StatelessWidget {
  const OzetTab({super.key, required this.kurlar, this.now});

  final KurDenetleyici kurlar;

  /// Testlerde sabit tarih verilebilir.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = now ?? DateTime.now();
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: Af.ink,
        onRefresh: kurlar.yenile,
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
            const SectionCard(
              title: 'Merkez bankaları',
              trailing: Pill('Yakında'),
              child: EmptyNote(
                icon: Icons.account_balance_outlined,
                text:
                    'FED, ECB ve TCMB\'nin son duyuruları burada olacak. '
                    'Dokununca duyurunun kendisi açılacak.',
              ),
            ),
            const SizedBox(height: 12),
            const SectionCard(
              title: 'Takip listem',
              trailing: Pill('Yakında'),
              child: EmptyNote(
                icon: Icons.bookmark_border,
                text: 'Takip etmek istediğin kalemleri ve kısa notlarını '
                    'buraya ekleyebileceksin.',
              ),
            ),
            const SizedBox(height: 12),
            const _BulletinCard(),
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
        metin = 'Kurlar alınamadı. ${kurlar.sonHata!.aciklama} '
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
              Text('Döviz kurları', style: Theme.of(context).textTheme.titleMedium),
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
                  child: r + 1 < kutular.length ? kutular[r + 1] : const SizedBox(),
                ),
              ],
            ),
          ),
        ],
      ],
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

/// Koyu bülten kartı (tuvaldeki "Günlük bülten hazır"). Bülten maddesine
/// kadar pasif.
class _BulletinCard extends StatelessWidget {
  const _BulletinCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Af.ink,
        borderRadius: BorderRadius.circular(Af.radiusCard),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Günlük bülten',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Günün gündemini kaydedip arşivden açabileceksin.',
                  style: TextStyle(fontSize: 12, color: Af.text3),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Pill('Yakında', dark: false),
        ],
      ),
    );
  }
}
