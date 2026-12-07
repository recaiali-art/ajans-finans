import 'package:flutter/material.dart';

import '../../domain/takip.dart';
import '../../state/takip_denetleyici.dart';
import '../theme.dart';

/// "Takip listene ekle" alt sayfasını açar (tuval: "Takip listesine ekle —
/// mobil").
Future<void> takipEkleAc(BuildContext context, TakipDenetleyici takip) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Af.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Af.radiusSheet)),
    ),
    builder: (_) => TakipEkleSayfasi(takip: takip),
  );
}

class TakipEkleSayfasi extends StatefulWidget {
  const TakipEkleSayfasi({super.key, required this.takip});

  final TakipDenetleyici takip;

  @override
  State<TakipEkleSayfasi> createState() => _TakipEkleSayfasiState();
}

class _TakipEkleSayfasiState extends State<TakipEkleSayfasi> {
  late final List<String> _kurlar = eklenebilirKurlar(widget.takip.liste);
  late bool _kurTuru = _kurlar.isNotEmpty;
  String? _kod;
  final _ad = TextEditingController();
  final _baglanti = TextEditingController();
  final _not = TextEditingController();
  TakipHatasi? _hata;
  bool _kaydediliyor = false;

  @override
  void dispose() {
    _ad.dispose();
    _baglanti.dispose();
    _not.dispose();
    super.dispose();
  }

  Future<void> _ekle() async {
    setState(() => _kaydediliyor = true);
    final h = _kurTuru
        ? await widget.takip.kurEkle(_kod, not: _not.text)
        : await widget.takip.serbestEkle(
            ad: _ad.text,
            not: _not.text,
            baglanti: _baglanti.text,
          );
    if (!mounted) return;
    if (h == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _hata = h;
        _kaydediliyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final etiket = tema.bodySmall?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Af.label,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Takip listene ekle', style: tema.headlineSmall),
            const SizedBox(height: 14),
            _TurSecimi(
              kur: _kurTuru,
              onDegisti: (v) => setState(() {
                _kurTuru = v;
                _hata = null;
              }),
            ),
            const SizedBox(height: 14),
            if (_kurTuru) ...[
              Text('Hangi kur?', style: etiket),
              const SizedBox(height: 8),
              if (_kurlar.isEmpty)
                Text('Dört kurun hepsi zaten listende.', style: tema.bodySmall)
              else
                Row(
                  children: [
                    for (var i = 0; i < _kurlar.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _Secenek(
                          key: ValueKey('kur-sec-${_kurlar[i]}'),
                          yazi: _kurlar[i],
                          secili: _kod == _kurlar[i],
                          vurgu: true,
                          onTap: () => setState(() {
                            _kod = _kurlar[i];
                            _hata = null;
                          }),
                        ),
                      ),
                    ],
                  ],
                ),
              const SizedBox(height: 8),
              Text(
                'Fiyat TCMB satış kurundan gelir, bülten tarihiyle yazılır.',
                style: tema.bodySmall,
              ),
            ] else ...[
              Text('Adı', style: etiket),
              const SizedBox(height: 6),
              _Alan(
                key: const ValueKey('alan-ad'),
                denetleyici: _ad,
                ipucu: 'Örn. Konut kredisi faizi',
              ),
              const SizedBox(height: 12),
              Text('Bağlantı (isteğe bağlı)', style: etiket),
              const SizedBox(height: 6),
              _Alan(
                key: const ValueKey('alan-baglanti'),
                denetleyici: _baglanti,
                ipucu: 'https://',
                klavye: TextInputType.url,
              ),
              const SizedBox(height: 8),
              Text(
                'Bu kalemde fiyat görünmez; adı, notun ve bağlantın durur.',
                style: tema.bodySmall,
              ),
            ],
            const SizedBox(height: 14),
            Text('Kısa not (isteğe bağlı)', style: etiket),
            const SizedBox(height: 6),
            _Alan(
              key: const ValueKey('alan-not'),
              denetleyici: _not,
              ipucu: _kurTuru
                  ? 'Örn. Okul taksidi için'
                  : 'Örn. Her ayın 3\'ünde açıklanıyor',
              sinir: notSiniri,
            ),
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'En çok $notSiniri harf',
                style: TextStyle(fontSize: 11, color: Af.muted),
              ),
            ),
            if (_hata != null) ...[
              const SizedBox(height: 8),
              Text(
                _hata!.aciklama,
                style: tema.bodySmall?.copyWith(
                  color: Af.warnText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _Dugme(
                    yazi: 'Vazgeç',
                    koyu: false,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Dugme(
                    key: const ValueKey('ekle-onay'),
                    yazi: 'Ekle',
                    koyu: true,
                    onTap: _kaydediliyor ? null : _ekle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kur / Kendi kalemim seçim şeridi.
class _TurSecimi extends StatelessWidget {
  const _TurSecimi({required this.kur, required this.onDegisti});

  final bool kur;
  final ValueChanged<bool> onDegisti;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Af.soft,
        borderRadius: BorderRadius.circular(Af.radiusCard),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Secenek(
              key: const ValueKey('tur-kur'),
              yazi: 'Kur',
              secili: kur,
              onTap: () => onDegisti(true),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _Secenek(
              key: const ValueKey('tur-serbest'),
              yazi: 'Kendi kalemim',
              secili: !kur,
              onTap: () => onDegisti(false),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hap biçimli seçim düğmesi. [vurgu] olanda seçili hal lime, değilse koyudur.
class _Secenek extends StatelessWidget {
  const _Secenek({
    super.key,
    required this.yazi,
    required this.secili,
    required this.onTap,
    this.vurgu = false,
  });

  final String yazi;
  final bool secili;
  final bool vurgu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color zemin;
    final Color yaziRengi;
    BorderSide kenar = BorderSide.none;
    if (vurgu) {
      zemin = secili ? Af.lime : Af.card;
      yaziRengi = Af.ink;
      kenar = BorderSide(color: secili ? Af.lime : Af.navLine);
    } else {
      zemin = secili ? Af.ink : Colors.transparent;
      yaziRengi = secili ? Colors.white : Af.label;
    }
    return Semantics(
      selected: secili,
      button: true,
      child: Material(
        color: zemin,
        shape: StadiumBorder(side: kenar),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Af.touch),
            child: Center(
              child: Text(
                yazi,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: vurgu ? 14 : 13,
                  fontWeight: FontWeight.w600,
                  color: yaziRengi,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Alan extends StatelessWidget {
  const _Alan({
    super.key,
    required this.denetleyici,
    required this.ipucu,
    this.klavye,
    this.sinir,
  });

  final TextEditingController denetleyici;
  final String ipucu;
  final TextInputType? klavye;
  final int? sinir;

  @override
  Widget build(BuildContext context) {
    final kenar = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Af.radiusField),
      borderSide: const BorderSide(color: Af.navLine),
    );
    return TextField(
      controller: denetleyici,
      keyboardType: klavye,
      maxLength: sinir,
      style: const TextStyle(fontSize: 14, color: Af.ink),
      decoration: InputDecoration(
        hintText: ipucu,
        hintStyle: const TextStyle(fontSize: 14, color: Af.muted),
        counterText: '',
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        filled: true,
        fillColor: Af.card,
        border: kenar,
        enabledBorder: kenar,
        focusedBorder: kenar.copyWith(
          borderSide: const BorderSide(color: Af.ink, width: 1.5),
        ),
      ),
    );
  }
}

class _Dugme extends StatelessWidget {
  const _Dugme({
    super.key,
    required this.yazi,
    required this.koyu,
    required this.onTap,
  });

  final String yazi;
  final bool koyu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: koyu ? Af.ink : Af.soft,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(
              yazi,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: koyu ? Colors.white : Af.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
