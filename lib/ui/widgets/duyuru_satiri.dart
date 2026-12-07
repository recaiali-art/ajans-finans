import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../domain/duyuru.dart';
import '../../domain/kayit.dart';
import '../theme.dart';

/// Duyurunun yanında yazan zaman, İstanbul saatiyle: "26.11 18:27". Saat
/// verilmemişse yalnız gün ("26.11"), zaman yoksa "zaman bilinmiyor".
String duyuruZamani(DateTime? yayin) {
  if (yayin == null) return 'zaman bilinmiyor';
  final t = istanbulSaati(yayin);
  if (t.hour == 0 && t.minute == 0 && t.second == 0) return bultenGunuYazi(t);
  return kisaZaman(t);
}

/// Satırın alt yazısı: "FED para politikası · 24.11 22:00 · İngilizce".
String duyuruAltYazi(Duyuru d, {bool dilYaz = true}) {
  final k = DuyuruKaynagi.kisaAddan(d.bilgi.kaynak);
  return [
    k?.uzunAd ?? d.bilgi.kaynak,
    duyuruZamani(d.bilgi.yayin),
    if (dilYaz && (k?.ingilizce ?? false)) 'İngilizce',
  ].join(' · ');
}

/// Duyuruyu kaynağın kendi sayfasında, tarayıcıda açar.
Future<void> duyuruAc(BuildContext context, Duyuru d) async {
  final uri = Uri.tryParse(d.baglanti);
  final acildi =
      uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!acildi && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
  }
}

/// Tek duyuru satırı (tuval: "Duyurular — mobil"). Solda kaynak rozeti,
/// ortada iki satıra kadar başlık ve kaynak · zaman; dokununca tarayıcı.
class DuyuruSatiri extends StatelessWidget {
  const DuyuruSatiri({
    super.key,
    required this.duyuru,
    this.ozet = false,
    this.sonSatir = false,
  });

  final Duyuru duyuru;

  /// Özet kartındaki kısa hali: dil yazısı ve sağdaki ok yok.
  final bool ozet;
  final bool sonSatir;

  @override
  Widget build(BuildContext context) {
    final kaynak = duyuru.bilgi.kaynak;
    final tcmb = kaynak == DuyuruKaynagi.tcmb.kisaAd;
    final alt = duyuruAltYazi(duyuru, dilYaz: !ozet);
    return Semantics(
      button: true,
      label: '$kaynak: ${duyuru.baslik}, $alt, tarayıcıda aç',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => duyuruAc(context, duyuru),
        child: Container(
          constraints: const BoxConstraints(minHeight: Af.row),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: sonSatir ? Colors.transparent : Af.line,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tcmb ? Af.ink : Af.page,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  kaynak,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: tcmb ? Af.lime : Af.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      duyuru.baslik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: Af.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      alt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Af.muted,
                        fontFeatures: Af.tabular,
                      ),
                    ),
                  ],
                ),
              ),
              if (!ozet) ...[
                const SizedBox(width: 10),
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Af.soft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.open_in_new, size: 16, color: Af.ink),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
