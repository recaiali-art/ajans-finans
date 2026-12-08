import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/bulten.dart';
import '../../domain/kayit.dart';
import '../../state/bulten_denetleyici.dart';
import '../theme.dart';
import '../widgets/bulten_bolumleri.dart';

/// Arşiv sekmesi (tuval: "Arşiv — mobil (günler)"). Kaydedilen günler ay ay,
/// en yenisi başta. Bir güne dokununca o günün kaydı açılır.
class ArsivTab extends StatelessWidget {
  const ArsivTab({
    super.key,
    required this.bulten,
    required this.onGunAc,
    required this.onBugunAc,
  });

  final BultenDenetleyici bulten;
  final ValueChanged<GunlukBulten> onGunAc;

  /// Boş arşivdeki "Bugünü kaydet": Bugünün gündemi ekranını açar.
  final VoidCallback onBugunAc;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: bulten,
        builder: (context, _) {
          final gunler = bulten.arsiv;
          final aylar = <String, List<GunlukBulten>>{};
          for (final g in gunler) {
            (aylar[ayYil(g.gun)] ??= []).add(g);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              Text('Arşiv', style: tema.headlineMedium),
              Text(
                gunler.isEmpty
                    ? 'Telefonda saklanır'
                    : '${gunler.length} gün kayıtlı · telefonda saklanır',
                style: tema.bodySmall?.copyWith(fontFeatures: Af.tabular),
              ),
              const SizedBox(height: 12),
              if (gunler.isEmpty)
                _BosArsiv(onBugunAc: onBugunAc)
              else ...[
                for (final ay in aylar.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                    child: Text(
                      ay.key,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Af.label,
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Af.card,
                      borderRadius: BorderRadius.circular(Af.radiusCard),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < ay.value.length; i++)
                          _GunSatiri(
                            gun: ay.value[i],
                            ilk: identical(ay.value[i], gunler.first),
                            sonSatir: i == ay.value.length - 1,
                            onTap: () => onGunAc(ay.value[i]),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Her gün tek kayıt. Bir güne dokununca o gün kaydettiğin '
                    'kurlar, duyurular ve notun açılır. İnternet gerekmez.',
                    style: tema.bodySmall?.copyWith(
                      color: Af.label,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _GunSatiri extends StatelessWidget {
  const _GunSatiri({
    required this.gun,
    required this.ilk,
    required this.sonSatir,
    required this.onTap,
  });

  final GunlukBulten gun;

  /// Arşivin en yeni günü: rozeti lime.
  final bool ilk;
  final bool sonSatir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = gun.gun;
    final alt =
        '${bultenOzeti(gun)} · kayıt ${saatYazi(istanbulSaati(gun.kaydedildi))}';
    return Semantics(
      button: true,
      label: '${gunBasligi(g)}, ${bultenOzeti(gun)}',
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('arsiv-${gunAnahtari(g)}'),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: sonSatir ? Colors.transparent : Af.line,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: Af.touch,
                height: Af.touch,
                decoration: BoxDecoration(
                  color: ilk ? Af.lime : Af.soft,
                  borderRadius: BorderRadius.circular(Af.radiusField),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      gunIki(g),
                      style: const TextStyle(
                        fontFamily: Af.display,
                        fontSize: 17,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: Af.ink,
                        fontFeatures: Af.tabular,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ayKisaAdlari[g.month - 1],
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: Af.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gunAdlari[g.weekday - 1],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Af.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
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
              const Icon(Icons.chevron_right, size: 20, color: Af.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _BosArsiv extends StatelessWidget {
  const _BosArsiv({required this.onBugunAc});

  final VoidCallback onBugunAc;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: Af.card,
        borderRadius: BorderRadius.circular(Af.radiusCard),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Arşivin henüz boş', style: tema.titleMedium),
          const SizedBox(height: 10),
          Text(
            "Özet'teki \"Bugünün gündemi\" kartından günün kurlarını, "
            'duyurularını ve notunu kaydet; burada gün gün birikir.',
            style: tema.bodySmall?.copyWith(
              fontSize: 13,
              color: Af.label,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: const ValueKey('arsiv-bugunu-kaydet'),
            onPressed: onBugunAc,
            style: FilledButton.styleFrom(
              backgroundColor: Af.ink,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, Af.touch),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontFamily: Af.body,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Bugünü kaydet'),
          ),
        ],
      ),
    );
  }
}

/// Arşivdeki bir gün (tuval: "Arşivdeki gün — mobil"). Kaydedildiği haliyle
/// durur, değiştirilmez.
class ArsivGunEkrani extends StatelessWidget {
  const ArsivGunEkrani({super.key, required this.gun, required this.altMenu});

  final GunlukBulten gun;

  /// Ana kabuktaki alt menü (Arşiv seçili).
  final Widget altMenu;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      bottomNavigationBar: altMenu,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            GeriBaslik(
              baslik: gunBasligi(gun.gun),
              altYazi:
                  'Arşiv kaydı · kaydedildi ${kisaZaman(istanbulSaati(gun.kaydedildi))}',
              geriEtiketi: 'Arşive dön',
            ),
            const SizedBox(height: 12),
            if (gun.not.isNotEmpty) ...[
              Container(
                decoration: BoxDecoration(
                  color: Af.ink,
                  borderRadius: BorderRadius.circular(Af.radiusCard),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Günün notu',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Af.text3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      gun.not,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            BultenKurKarti(
              bulten: gun.kurBulteni,
              bosMetin: 'Kayıt anında telefonda TCMB bülteni yoktu.',
            ),
            const SizedBox(height: 12),
            BultenDuyuruKarti(
              duyurular: gun.duyurular,
              altYazi: 'O gün kaydedilenler · dokununca tarayıcıda açılır',
              bosMetin:
                  'Kayıt anında son $bultenDuyuruGunu günde duyuru yoktu.',
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Geçmiş gün değiştirilemez; kaydedildiği haliyle durur. '
                'Sayılar o günün TCMB bültenidir, bugünün değil.',
                style: tema.bodySmall?.copyWith(color: Af.label, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
