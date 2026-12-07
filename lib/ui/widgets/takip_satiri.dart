import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../domain/kayit.dart';
import '../../domain/kur.dart';
import '../../domain/takip.dart';
import '../theme.dart';

/// Takip listesinin tek satırı (tuval: "Takip listem — mobil" ve "Takip
/// listesi — durumlar"). Solda yuvarlak kısaltma, ortada ad ve not; sağda kur
/// kaleminde TCMB satışı ve bülten günü, kendi kaleminde bağlantı düğmesi.
class TakipSatiri extends StatelessWidget {
  const TakipSatiri({
    super.key,
    required this.kalem,
    required this.fiyat,
    required this.ilk,
    this.ozet = false,
    this.duzenleme = false,
    this.siraTutamaci,
    this.onSil,
  });

  final TakipKalemi kalem;

  /// Kur kalemi değilse ya da hiç bülten yoksa null.
  final TakipFiyati? fiyat;

  /// Listenin ilk kalemi koyu yuvarlakla gösterilir (renk anlam taşımaz).
  final bool ilk;

  /// Özet kartındaki kısa hali: kur kaleminde yalnız kod, bağlantı yerine "not".
  final bool ozet;
  final bool duzenleme;

  /// Düzenlemede soldaki sıralama tutamacı.
  final Widget? siraTutamaci;
  final VoidCallback? onSil;

  bool get _kur => kalem.kurKodu != null;

  String get _kisaltma {
    if (_kur) return kalem.kurKodu!;
    final harfler = kalem.ad.replaceAll(
      RegExp(r'[^A-Za-zÇĞİÖŞÜçğıöşü0-9]'),
      '',
    );
    final k = harfler.length > 3 ? harfler.substring(0, 3) : harfler;
    return k.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final ad = ozet && _kur ? kalem.kurKodu! : kalem.ad;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Af.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            if (duzenleme && siraTutamaci != null) ...[
              siraTutamaci!,
              const SizedBox(width: 6),
            ],
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ilk ? Af.ink : Af.page,
                shape: BoxShape.circle,
              ),
              child: Text(
                _kisaltma,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: ilk ? Af.lime : Af.ink,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Af.ink,
                    ),
                  ),
                  if (kalem.not.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      kalem.not,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: Af.muted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (duzenleme)
              _SilDugmesi(ad: kalem.ad, onTap: onSil)
            else if (_kur)
              _Fiyat(fiyat: fiyat)
            else if (ozet)
              const Text(
                'not',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Af.muted,
                ),
              )
            else if (kalem.baglanti != null)
              _BaglantiDugmesi(ad: kalem.ad, adres: kalem.baglanti!),
          ],
        ),
      ),
    );
  }
}

/// Sağdaki fiyat: TCMB satış ve bülten günü. Veri yoksa "—" ve açıklama;
/// sıfır yazılmaz. Eski bülten kırmızı yazıyla belirtilir.
class _Fiyat extends StatelessWidget {
  const _Fiyat({required this.fiyat});

  final TakipFiyati? fiyat;

  @override
  Widget build(BuildContext context) {
    final f = fiyat;
    const ust = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      fontFeatures: Af.tabular,
    );
    const alt = TextStyle(
      fontSize: 11,
      color: Af.muted,
      fontFeatures: Af.tabular,
    );
    final String buyuk;
    final String kucuk;
    var uyari = false;
    if (f == null) {
      buyuk = '—';
      kucuk = 'kur alınmadı';
      uyari = true;
    } else if (f.satis == null) {
      buyuk = '—';
      kucuk = 'veri yok';
      uyari = true;
    } else {
      buyuk = sayi(f.satis, basamak: kurBasamak);
      final gun = bultenGunuYazi(f.bultenGunu);
      uyari = f.durum == KurDurumu.eski;
      kucuk = uyari ? 'eski · TCMB $gun' : 'TCMB $gun';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          buyuk,
          style: ust.copyWith(color: buyuk == '—' ? Af.text2 : Af.ink),
        ),
        const SizedBox(height: 1),
        Text(
          kucuk,
          style: uyari
              ? alt.copyWith(color: Af.warnText, fontWeight: FontWeight.w600)
              : alt,
        ),
      ],
    );
  }
}

class _BaglantiDugmesi extends StatelessWidget {
  const _BaglantiDugmesi({required this.ad, required this.adres});

  final String ad;
  final String adres;

  Future<void> _ac(BuildContext context) async {
    final uri = Uri.tryParse(adres);
    final acildi =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!acildi && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Bağlantıyı aç: $ad',
      excludeSemantics: true,
      child: Material(
        color: Af.soft,
        shape: const CircleBorder(),
        child: InkWell(
          key: ValueKey('baglanti-$ad'),
          customBorder: const CircleBorder(),
          onTap: () => _ac(context),
          child: const SizedBox(
            width: Af.touch,
            height: Af.touch,
            child: Icon(Icons.open_in_new, size: 18, color: Af.ink),
          ),
        ),
      ),
    );
  }
}

class _SilDugmesi extends StatelessWidget {
  const _SilDugmesi({required this.ad, required this.onTap});

  final String ad;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Sil: $ad',
      excludeSemantics: true,
      child: Material(
        color: Af.card,
        shape: const CircleBorder(
          side: BorderSide(color: Af.warnLine, width: 1.5),
        ),
        child: InkWell(
          key: ValueKey('sil-$ad'),
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: Af.touch,
            height: Af.touch,
            child: Icon(Icons.delete_outline, size: 18, color: Af.warnText),
          ),
        ),
      ),
    );
  }
}
