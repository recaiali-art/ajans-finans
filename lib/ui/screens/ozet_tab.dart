import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Özet sekmesi (tuval: "Kontrol merkezi — mobil"). İskelet sürümünde bölümler
/// boş durum açıklamasıyla gelir; veriler sonraki maddelerde bağlanır.
class OzetTab extends StatelessWidget {
  const OzetTab({super.key, this.now});

  /// Testlerde sabit tarih verilebilir.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = now ?? DateTime.now();
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          _Header(subtitle: '${uzunTarih(today)} · İstanbul'),
          const SizedBox(height: 16),
          const SectionCard(
            title: 'Döviz kurları',
            trailing: Pill('Yakında'),
            child: EmptyNote(
              icon: Icons.currency_exchange,
              text:
                  'TCMB gösterge kurları burada olacak. Her kurun yanında '
                  'kaynağı ve bülten tarihi yazacak.',
            ),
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
