import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/kayit.dart';
import '../../domain/kur.dart';
import '../../domain/takip.dart';
import '../../state/kur_denetleyici.dart';
import '../../state/takip_denetleyici.dart';
import '../theme.dart';
import '../widgets/takip_satiri.dart';
import 'takip_ekle.dart';

/// "Takip listem" ekranı (tuval: "Takip listem — mobil"). Özet'teki "Tümü"
/// ile açılır. "Düzenle" ile sıralama tutamacı ve sil düğmesi çıkar.
class TakipListemEkrani extends StatefulWidget {
  const TakipListemEkrani({
    super.key,
    required this.takip,
    required this.kurlar,
    required this.altMenu,
    this.now,
  });

  final TakipDenetleyici takip;
  final KurDenetleyici kurlar;

  /// Ana kabuktaki alt menü (Özet seçili).
  final Widget altMenu;
  final DateTime? now;

  @override
  State<TakipListemEkrani> createState() => _TakipListemEkraniState();
}

class _TakipListemEkraniState extends State<TakipListemEkrani> {
  bool _duzenleme = false;

  Future<void> _sil(TakipKalemi k) async {
    final messenger = ScaffoldMessenger.of(context);
    final sonuc = await widget.takip.sil(k.id);
    if (sonuc == null) return;
    final (kalem, sira) = sonuc;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${kalem.kurKodu ?? kalem.ad} listeden çıkarıldı'),
          action: SnackBarAction(
            label: 'Geri al',
            onPressed: () => widget.takip.geriKoy(kalem, sira),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      bottomNavigationBar: widget.altMenu,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.takip, widget.kurlar]),
          builder: (context, _) {
            final liste = widget.takip.liste;
            final simdi = widget.now ?? DateTime.now();
            final bulten = widget.kurlar.bulten;
            final kurVar = liste.any((k) => k.kurKodu != null);
            final altBaslik = [
              '${liste.length} kalem',
              if (kurVar && bulten != null)
                'kurlar TCMB ${bultenGunuYazi(bulten.tarih)}',
            ].join(' · ');

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                Row(
                  children: [
                    _YuvarlakDugme(
                      etiket: 'Özet\'e dön',
                      ikon: Icons.chevron_left,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Takip listem', style: tema.headlineMedium),
                          Text(
                            altBaslik,
                            style: tema.bodySmall?.copyWith(
                              fontFeatures: Af.tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (liste.isNotEmpty)
                      _HapDugme(
                        key: const ValueKey('duzenle'),
                        yazi: _duzenleme ? 'Bitti' : 'Düzenle',
                        koyu: _duzenleme,
                        onTap: () => setState(() => _duzenleme = !_duzenleme),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (liste.isEmpty)
                  TakipBosKart(onEkle: () => takipEkleAc(context, widget.takip))
                else
                  _Kalemler(
                    liste: liste,
                    bulten: bulten,
                    simdi: simdi,
                    duzenleme: _duzenleme,
                    onTasi: widget.takip.tasi,
                    onSil: _sil,
                  ),
                if (liste.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  TakipEkleKarti(
                    onTap: () => takipEkleAc(context, widget.takip),
                  ),
                ],
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Kurlar TCMB satış fiyatıyla ve bülten tarihiyle görünür. '
                    'Kendi eklediğin kalemlerde fiyat yok; notun ve bağlantın durur.',
                    style: tema.bodySmall?.copyWith(
                      color: Af.label,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Kalemler extends StatelessWidget {
  const _Kalemler({
    required this.liste,
    required this.bulten,
    required this.simdi,
    required this.duzenleme,
    required this.onTasi,
    required this.onSil,
  });

  final List<TakipKalemi> liste;
  final KurBulteni? bulten;
  final DateTime simdi;
  final bool duzenleme;
  final void Function(int, int) onTasi;
  final void Function(TakipKalemi) onSil;

  Widget _satir(BuildContext context, int i) {
    final k = liste[i];
    return DecoratedBox(
      key: ValueKey(k.id),
      decoration: BoxDecoration(
        color: Af.card,
        border: Border(
          bottom: BorderSide(
            color: i == liste.length - 1 ? Colors.transparent : Af.line,
          ),
        ),
      ),
      child: TakipSatiri(
        kalem: k,
        fiyat: takipFiyati(k, bulten, simdi),
        ilk: i == 0,
        duzenleme: duzenleme,
        siraTutamaci: ReorderableDragStartListener(
          index: i,
          child: Semantics(
            label: 'Sırasını değiştir: ${k.ad}',
            child: const SizedBox(
              width: 28,
              height: Af.touch,
              child: Icon(Icons.drag_handle, size: 20, color: Af.text2),
            ),
          ),
        ),
        onSil: () => onSil(k),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            child: Text(
              'Kalemlerin',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (duzenleme)
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: liste.length,
              onReorder: onTasi,
              itemBuilder: _satir,
            )
          else
            for (var i = 0; i < liste.length; i++) _satir(context, i),
          if (duzenleme)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              child: Text(
                'Sırayı değiştirmek için soldaki tutamaçtan tutup sürükle.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

/// Koyu "Takip listene ekle" kartı.
class TakipEkleKarti extends StatelessWidget {
  const TakipEkleKarti({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('takip-ekle'),
      color: Af.ink,
      borderRadius: BorderRadius.circular(Af.radiusCard),
      child: InkWell(
        borderRadius: BorderRadius.circular(Af.radiusCard),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Takip listene ekle',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Kur ya da kendi kalemin, kısa notuyla',
                        style: TextStyle(fontSize: 12, color: Af.text3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Af.lime,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 20, color: Af.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Liste boşken gösterilen kart (tuval: "Takip listesi — durumlar").
class TakipBosKart extends StatelessWidget {
  const TakipBosKart({super.key, required this.onEkle, this.baslik = true});

  final VoidCallback onEkle;

  /// Özet kartının içinde başlık zaten var.
  final bool baslik;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final icerik = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (baslik) ...[
          Text('Takip listen boş', style: tema.titleMedium),
          const SizedBox(height: 10),
        ],
        Text(
          'Bir kur ya da kendi kalemini ekle; Özet\'te en üstteki $ozetteTakipSayisi kalem görünür.',
          style: tema.bodySmall?.copyWith(
            fontSize: 13,
            color: Af.label,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 10),
        _HapDugme(
          key: const ValueKey('bos-ekle'),
          yazi: 'Takip listene ekle',
          koyu: true,
          onTap: onEkle,
        ),
      ],
    );
    if (!baslik) return icerik;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: Af.card,
        borderRadius: BorderRadius.circular(Af.radiusCard),
      ),
      child: icerik,
    );
  }
}

class _HapDugme extends StatelessWidget {
  const _HapDugme({
    super.key,
    required this.yazi,
    required this.koyu,
    required this.onTap,
  });

  final String yazi;
  final bool koyu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: koyu ? Af.ink : Af.card,
      shape: const StadiumBorder(),
      child: InkWell(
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
                  color: koyu ? Colors.white : Af.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _YuvarlakDugme extends StatelessWidget {
  const _YuvarlakDugme({
    required this.etiket,
    required this.ikon,
    required this.onTap,
  });

  final String etiket;
  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: etiket,
      excludeSemantics: true,
      child: Material(
        color: Af.card,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: Af.touch,
            height: Af.touch,
            child: Icon(ikon, size: 22, color: Af.ink),
          ),
        ),
      ),
    );
  }
}
