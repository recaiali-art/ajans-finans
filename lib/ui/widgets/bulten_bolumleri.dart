import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/kayit.dart';
import '../../domain/kur.dart';
import '../theme.dart';
import 'duyuru_satiri.dart';

/// Geri düğmeli ekran başlığı (tuval: "Bugünün gündemi — mobil",
/// "Arşivdeki gün — mobil").
class GeriBaslik extends StatelessWidget {
  const GeriBaslik({
    super.key,
    required this.baslik,
    required this.altYazi,
    required this.geriEtiketi,
  });

  final String baslik;
  final String altYazi;
  final String geriEtiketi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Row(
      children: [
        Semantics(
          button: true,
          label: geriEtiketi,
          excludeSemantics: true,
          child: Material(
            color: Af.card,
            shape: const CircleBorder(),
            child: InkWell(
              key: const ValueKey('geri'),
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).pop(),
              child: const SizedBox(
                width: Af.touch,
                height: Af.touch,
                child: Icon(Icons.chevron_left, size: 22, color: Af.ink),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(baslik, style: tema.headlineMedium),
              Text(
                altYazi,
                style: tema.bodySmall?.copyWith(fontFeatures: Af.tabular),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bültendeki "Kurlar" kartı: USD, EUR, GBP, CHF için TCMB satış ve alış.
/// Bülten yoksa sıfır değil "—" ve [bosMetin] yazar.
class BultenKurKarti extends StatelessWidget {
  const BultenKurKarti({
    super.key,
    required this.bulten,
    required this.bosMetin,
    this.alindiYaz = false,
  });

  final KurBulteni? bulten;
  final String bosMetin;

  /// Kaynak satırına indirme zamanı da yazılsın mı ("alındı 07.12 08:10").
  final bool alindiYaz;

  @override
  Widget build(BuildContext context) {
    final b = bulten;
    final kaynak = b == null
        ? 'TCMB gösterge kurları'
        : [
            'TCMB gösterge kurları',
            'bülten ${bultenGunuYazi(b.tarih)}',
            if (alindiYaz) 'alındı ${kisaZaman(istanbulSaati(b.alindi))}',
          ].join(' · ');
    return _Kart(
      baslik: 'Kurlar',
      altYazi: kaynak,
      children: [
        if (b == null)
          _BosSatir(metin: bosMetin, anahtar: 'kur-yok')
        else ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 6, 8, 2),
            child: Row(
              children: [
                Expanded(child: _SutunBasi('Döviz')),
                SizedBox(width: 88, child: _SutunBasi('Satış', sag: true)),
                SizedBox(width: 88, child: _SutunBasi('Alış', sag: true)),
              ],
            ),
          ),
          for (var i = 0; i < ozetKurKodlari.length; i++)
            _KurSatiri(
              kod: ozetKurKodlari[i],
              kur: b.kur(ozetKurKodlari[i]),
              sonSatir: i == ozetKurKodlari.length - 1,
            ),
        ],
      ],
    );
  }
}

/// Bültendeki "Duyurular" kartı. Satıra dokununca duyuru tarayıcıda açılır.
class BultenDuyuruKarti extends StatelessWidget {
  const BultenDuyuruKarti({
    super.key,
    required this.duyurular,
    required this.altYazi,
    required this.bosMetin,
  });

  final List<Duyuru> duyurular;
  final String altYazi;
  final String bosMetin;

  @override
  Widget build(BuildContext context) {
    return _Kart(
      baslik: 'Duyurular',
      altYazi: altYazi,
      children: [
        if (duyurular.isEmpty)
          _BosSatir(metin: bosMetin, anahtar: 'duyuru-yok')
        else
          for (var i = 0; i < duyurular.length; i++)
            DuyuruSatiri(
              duyuru: duyurular[i],
              sonSatir: i == duyurular.length - 1,
            ),
      ],
    );
  }
}

class _Kart extends StatelessWidget {
  const _Kart({
    required this.baslik,
    required this.altYazi,
    required this.children,
  });

  final String baslik;
  final String altYazi;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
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
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: tema.titleMedium),
                const SizedBox(height: 2),
                Text(
                  altYazi,
                  style: tema.bodySmall?.copyWith(fontFeatures: Af.tabular),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SutunBasi extends StatelessWidget {
  const _SutunBasi(this.yazi, {this.sag = false});

  final String yazi;
  final bool sag;

  @override
  Widget build(BuildContext context) {
    return Text(
      yazi,
      textAlign: sag ? TextAlign.right : TextAlign.left,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Af.muted,
      ),
    );
  }
}

class _KurSatiri extends StatelessWidget {
  const _KurSatiri({
    required this.kod,
    required this.kur,
    required this.sonSatir,
  });

  final String kod;
  final Kur? kur;
  final bool sonSatir;

  @override
  Widget build(BuildContext context) {
    final satis = sayi(kur?.satis, basamak: kurBasamak);
    final alis = sayi(kur?.alis, basamak: kurBasamak);
    return Semantics(
      label: kur == null
          ? '$kod: bu bültende yok'
          : '$kod: satış $satis, alış $alis',
      excludeSemantics: true,
      child: Container(
        key: ValueKey('bulten-kur-$kod'),
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: sonSatir ? Colors.transparent : Af.line),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                kod,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Af.ink,
                ),
              ),
            ),
            SizedBox(
              width: 88,
              child: Text(
                satis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kur?.satis == null ? Af.text3 : Af.ink,
                  fontFeatures: Af.tabular,
                ),
              ),
            ),
            SizedBox(
              width: 88,
              child: Text(
                alis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 13,
                  color: kur?.alis == null ? Af.text3 : Af.label,
                  fontFeatures: Af.tabular,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eksik bölüm: sıfır değil "—" ve kısa açıklama (tuval: "Bülten ve arşiv —
/// durumlar").
class _BosSatir extends StatelessWidget {
  const _BosSatir({required this.metin, required this.anahtar});

  final String metin;
  final String anahtar;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey(anahtar),
      constraints: const BoxConstraints(minHeight: Af.row),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              metin,
              style: const TextStyle(fontSize: 12, color: Af.muted),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            '—',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Af.text3,
            ),
          ),
        ],
      ),
    );
  }
}
