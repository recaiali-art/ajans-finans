import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/duyuru.dart';
import '../../state/duyuru_denetleyici.dart';
import '../theme.dart';
import '../widgets/duyuru_karti.dart';
import '../widgets/duyuru_satiri.dart';

/// "Duyurular" ekranı (tuval: "Duyurular — mobil"). Özet'teki "Tümü" ile
/// açılır. Üstteki düğmelerle kaynağa göre süzülür; aşağı çekince yenilenir.
class DuyurularEkrani extends StatefulWidget {
  const DuyurularEkrani({
    super.key,
    required this.duyurular,
    required this.altMenu,
  });

  final DuyuruDenetleyici duyurular;

  /// Ana kabuktaki alt menü (Özet seçili).
  final Widget altMenu;

  @override
  State<DuyurularEkrani> createState() => _DuyurularEkraniState();
}

class _DuyurularEkraniState extends State<DuyurularEkrani> {
  /// Seçili kaynak; null ise "Tümü".
  DuyuruKaynagi? _suzgec;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final d = widget.duyurular;
    return Scaffold(
      bottomNavigationBar: widget.altMenu,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: d,
          builder: (context, _) {
            final kontrol = d.sonKontrolAni;
            final liste = [
              for (final x in d.duyurular)
                if (_suzgec == null || x.bilgi.kaynak == _suzgec!.kisaAd) x,
            ];
            return RefreshIndicator(
              color: Af.ink,
              onRefresh: d.yenile,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: "Özet'e dön",
                        excludeSemantics: true,
                        child: Material(
                          color: Af.card,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).pop(),
                            child: const SizedBox(
                              width: Af.touch,
                              height: Af.touch,
                              child: Icon(
                                Icons.chevron_left,
                                size: 22,
                                color: Af.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Duyurular', style: tema.headlineMedium),
                            Text(
                              [
                                if (kontrol != null)
                                  'Son kontrol ${kisaZaman(istanbulSaati(kontrol))}',
                                '${d.kaynaklar.length} resmi kaynak',
                              ].join(' · '),
                              style: tema.bodySmall?.copyWith(
                                fontFeatures: Af.tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Suzgec(
                        yazi: 'Tümü',
                        secili: _suzgec == null,
                        onTap: () => setState(() => _suzgec = null),
                      ),
                      for (final k in d.kaynaklar)
                        _Suzgec(
                          yazi: k.kisaAd,
                          secili: _suzgec == k,
                          onTap: () => setState(() => _suzgec = k),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (d.duyurular.isEmpty)
                    DuyuruBosKart(duyurular: d)
                  else
                    Container(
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
                            child: Text(
                              _suzgec?.uzunAd ?? 'Son duyurular',
                              style: tema.titleMedium,
                            ),
                          ),
                          DuyuruHataSatirlari(duyurular: d),
                          if (liste.isEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                              child: Text(
                                'Bu kaynaktan kayıtlı duyuru yok.',
                                style: tema.bodySmall,
                              ),
                            ),
                          for (var i = 0; i < liste.length; i++)
                            DuyuruSatiri(
                              duyuru: liste[i],
                              sonSatir: i == liste.length - 1,
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Başlık kaynağın kendi dilinde durur. Dokununca duyurunun '
                      'resmi sayfası tarayıcıda açılır. Saatler İstanbul saatidir.',
                      style: tema.bodySmall?.copyWith(
                        color: Af.label,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Suzgec extends StatelessWidget {
  const _Suzgec({
    required this.yazi,
    required this.secili,
    required this.onTap,
  });

  final String yazi;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: secili,
      label: yazi,
      excludeSemantics: true,
      child: Material(
        color: secili ? Af.ink : Af.card,
        shape: const StadiumBorder(),
        child: InkWell(
          key: ValueKey('suzgec-$yazi'),
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Af.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  yazi,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: secili ? Colors.white : Af.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
