import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/duyuru.dart';
import '../../state/duyuru_denetleyici.dart';
import '../theme.dart';
import 'duyuru_satiri.dart';

/// Özet'teki "Duyurular" kartı (tuval: "Duyurular — durumlar"): en yeni üç
/// duyuru, kaynak ve kontrol zamanı, "Tümü". İnternet yoksa son kayıt
/// tarihiyle kalır ve bu yazılır.
class DuyuruOzetKarti extends StatelessWidget {
  const DuyuruOzetKarti({
    super.key,
    required this.duyurular,
    required this.onTumu,
  });

  final DuyuruDenetleyici duyurular;
  final VoidCallback onTumu;

  @override
  Widget build(BuildContext context) {
    final liste = duyurular.duyurular;
    if (liste.isEmpty) return DuyuruBosKart(duyurular: duyurular);
    final gosterilen = liste.take(ozetteDuyuruSayisi).toList();
    final kontrol = duyurular.sonKontrolAni;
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Duyurular',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          for (final k in duyurular.kaynaklar) k.kisaAd,
                          if (kontrol != null)
                            'kontrol ${kisaZaman(istanbulSaati(kontrol))}',
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(fontFeatures: Af.tabular),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const ValueKey('duyuru-tumu'),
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
                  child: const Text('Tümü'),
                ),
              ],
            ),
          ),
          DuyuruHataSatirlari(duyurular: duyurular),
          for (var i = 0; i < gosterilen.length; i++)
            DuyuruSatiri(
              duyuru: gosterilen[i],
              ozet: true,
              sonSatir: i == gosterilen.length - 1,
            ),
        ],
      ),
    );
  }
}

/// Hiç kayıtlı duyuru yokken (ilk açılış, internet yok).
class DuyuruBosKart extends StatelessWidget {
  const DuyuruBosKart({super.key, required this.duyurular});

  final DuyuruDenetleyici duyurular;

  @override
  Widget build(BuildContext context) {
    final String metin;
    if (duyurular.yukleniyor) {
      metin = 'Duyurular alınıyor…';
    } else if (duyurular.hatalar.isNotEmpty) {
      metin =
          'Duyurular alınamadı. ${duyurular.hatalar.values.first.aciklama}';
    } else {
      metin =
          "İnternete bağlanınca TCMB, FED ve ECB'nin son duyuruları gelir.";
    }
    return Container(
      decoration: BoxDecoration(
        color: Af.card,
        borderRadius: BorderRadius.circular(Af.radiusCard),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Henüz duyuru yok',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Text(metin, style: Theme.of(context).textTheme.bodySmall),
          if (!duyurular.yukleniyor) ...[
            const SizedBox(height: 10),
            FilledButton(
              key: const ValueKey('duyuru-yeniden'),
              onPressed: duyurular.yenile,
              style: FilledButton.styleFrom(
                backgroundColor: Af.ink,
                foregroundColor: Colors.white,
                minimumSize: const Size(Af.touch, Af.touch),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                textStyle: const TextStyle(
                  fontFamily: Af.body,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Yeniden dene'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Son yenilemede ulaşılamayan kaynaklar. Hepsi başarısızsa tek satırda
/// "Çevrimdışı", değilse kaynak başına bir satır. Eski kayıt tarihiyle durur.
class DuyuruHataSatirlari extends StatelessWidget {
  const DuyuruHataSatirlari({super.key, required this.duyurular});

  final DuyuruDenetleyici duyurular;

  @override
  Widget build(BuildContext context) {
    final hatalar = duyurular.hatalar;
    if (hatalar.isEmpty) return const SizedBox.shrink();
    final hepsi = hatalar.length == duyurular.kaynaklar.length;
    final kontrol = duyurular.sonKontrolAni;
    if (hepsi) {
      return _Satir(
        ikon: Icons.wifi_off,
        ust: 'Çevrimdışı · son kayıt gösteriliyor',
        alt: kontrol == null
            ? hatalar.values.first.aciklama
            : 'Son başarılı kontrol ${kisaZaman(istanbulSaati(kontrol))}',
      );
    }
    return Column(
      children: [
        for (final e in hatalar.entries)
          _Satir(
            ikon: Icons.error_outline,
            ust: '${e.key.yonelme} şu an ulaşılamadı',
            alt: _sonKayit(e.key),
          ),
      ],
    );
  }

  String _sonKayit(DuyuruKaynagi k) {
    final t = sonKontrol(duyurular.duyurular, k);
    return t == null
        ? 'Bu kaynaktan kayıt yok'
        : 'Listede ${kisaZaman(istanbulSaati(t))} kaydı duruyor';
  }
}

class _Satir extends StatelessWidget {
  const _Satir({required this.ikon, required this.ust, required this.alt});

  final IconData ikon;
  final String ust;
  final String alt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Row(
        children: [
          Icon(ikon, size: 20, color: Af.warnText),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ust,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Af.warnText,
                  ),
                ),
                Text(
                  alt,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Af.muted,
                    fontFeatures: Af.tabular,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

