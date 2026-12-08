import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/surum.dart';
import '../../domain/kayit.dart';
import '../../domain/yedek.dart';
import '../../state/yedek_denetleyici.dart';
import '../theme.dart';

/// Daha sekmesi (tuval: "Daha ve yedek — mobil"): yedeği dışa aktarma, geri
/// yükleme ve uygulama bilgisi. Durumlar tuvalde "Yedek — durumlar".
class DahaTab extends StatefulWidget {
  const DahaTab({super.key, required this.yedek});

  final YedekDenetleyici yedek;

  @override
  State<DahaTab> createState() => _DahaTabState();
}

class _DahaTabState extends State<DahaTab> {
  /// Son geri yükleme denemesinde dosya okunamadıysa nedeni.
  YedekHatasi? _hata;

  void _bildir(String metin, {SnackBarAction? eylem}) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(content: Text(metin), action: eylem));
  }

  Future<void> _disaAktar() async {
    setState(() => _hata = null);
    final s = await widget.yedek.disaAktar();
    if (!mounted) return;
    switch (s) {
      case DisaAktarma.kaydedildi:
        final y = widget.yedek.simdiki.sonYedek!;
        _bildir('Yedek kaydedildi · ${kisaZaman(istanbulSaati(y.alindi))}');
      case DisaAktarma.hata:
        _bildir('Yedek kaydedilemedi. Başka bir klasör seçip yeniden dene.');
      case DisaAktarma.vazgecildi:
        break;
    }
  }

  Future<void> _geriYukle() async {
    setState(() => _hata = null);
    final (y, h) = await widget.yedek.dosyaSec();
    if (!mounted) return;
    if (h != null) {
      setState(() => _hata = h);
      return;
    }
    if (y == null) return;
    final onay = await showDialog<bool>(
      context: context,
      builder: (_) => _GeriYukleOnayi(yedek: y, simdiki: widget.yedek.simdiki),
    );
    if (onay != true || !mounted) return;
    await widget.yedek.geriYukle(y);
    if (!mounted) return;
    final ne = y.alindi == null
        ? 'Yedek'
        : '${bultenGunuYazi(istanbulSaati(y.alindi!))} yedeği';
    _bildir(
      '$ne geri yüklendi',
      eylem: SnackBarAction(label: 'Geri al', onPressed: _geriAl),
    );
  }

  Future<void> _geriAl() async {
    final tamam = await widget.yedek.geriAl();
    if (!mounted) return;
    _bildir(tamam ? 'Önceki verin geri kondu' : 'Geri alınamadı');
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: widget.yedek,
        builder: (context, _) {
          final k = widget.yedek.simdiki;
          final calisiyor = widget.yedek.calisiyor;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              Text('Daha', style: tema.headlineMedium),
              Text('Yedek ve uygulama bilgisi', style: tema.bodySmall),
              const SizedBox(height: 12),
              const _Etiket('Yedek'),
              _Kart(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Takip listen, notların ve arşivdeki günler tek bir '
                      'dosyaya yazılır. Dosyayı nereye kaydedeceğini sen '
                      'seçersin (İndirilenler, Google Drive).',
                      style: tema.bodySmall?.copyWith(
                        fontSize: 13,
                        color: Af.label,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _Satir(
                      ad: 'Takip listesi',
                      deger: '${k.takipListesi.length} kalem',
                    ),
                    _Satir(ad: 'Arşiv', deger: '${k.arsiv.length} gün'),
                    _Satir(
                      ad: 'Son kurlar ve duyurular',
                      deger: k.kurBulteni == null
                          ? '—'
                          : 'TCMB · bülten ${bultenGunuYazi(k.kurBulteni!.tarih)}',
                      ikincil: true,
                      sonSatir: true,
                    ),
                    const SizedBox(height: 8),
                    _SonYedek(k.sonYedek),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('yedek-disa'),
                      onPressed: calisiyor ? null : _disaAktar,
                      icon: const Icon(Icons.download, color: Af.lime),
                      label: const Text('Yedeği dışa aktar'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Af.ink,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                        textStyle: _dugmeYazisi,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('yedek-geri'),
                      onPressed: calisiyor ? null : _geriYukle,
                      icon: const Icon(Icons.upload),
                      label: const Text('Yedekten geri yükle'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Af.ink,
                        minimumSize: const Size.fromHeight(48),
                        shape: const StadiumBorder(),
                        side: const BorderSide(color: Af.ink, width: 1.5),
                        textStyle: _dugmeYazisi,
                      ),
                    ),
                  ],
                ),
              ),
              if (_hata != null) ...[
                const SizedBox(height: 12),
                _HataKarti(_hata!),
              ],
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Geri yükleme şu anki verinin yerine geçer. Ondan önce şu '
                  'anki verinin kopyası telefonda saklanır; istersen geri '
                  'dönersin.',
                  style: tema.bodySmall?.copyWith(
                    color: Af.label,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _Etiket('Uygulama'),
              const _Kart(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    _Satir(ad: 'Sürüm', deger: uygulamaSurumu),
                    _Satir(
                      ad: 'Kaynaklar',
                      deger: 'TCMB · FED · ECB',
                      ikincil: true,
                      sonSatir: true,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const _dugmeYazisi = TextStyle(
  fontFamily: Af.body,
  fontSize: 14,
  fontWeight: FontWeight.w600,
);

class _Etiket extends StatelessWidget {
  const _Etiket(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
    child: Text(
      metin,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Af.label,
      ),
    ),
  );
}

class _Kart extends StatelessWidget {
  const _Kart({
    super.key,
    required this.child,
    required this.padding,
    this.uyari = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool uyari;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Af.card,
      borderRadius: BorderRadius.circular(Af.radiusCard),
      border: uyari ? Border.all(color: Af.warnLine, width: 1.5) : null,
    ),
    child: child,
  );
}

class _Satir extends StatelessWidget {
  const _Satir({
    required this.ad,
    required this.deger,
    this.ikincil = false,
    this.sonSatir = false,
  });

  final String ad;
  final String deger;

  /// Değer ikincil yazıyla (kaynak ve zaman gibi).
  final bool ikincil;
  final bool sonSatir;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: Af.touch),
    decoration: BoxDecoration(
      border: sonSatir
          ? null
          : const Border(bottom: BorderSide(color: Af.line)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 3,
          child: Text(ad, style: const TextStyle(fontSize: 14)),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(
            deger,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: ikincil ? 13 : 14,
              fontWeight: ikincil ? FontWeight.w400 : FontWeight.w600,
              color: ikincil ? Af.text2 : Af.ink,
              fontFeatures: Af.tabular,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SonYedek extends StatelessWidget {
  const _SonYedek(this.bilgi);

  final YedekBilgisi? bilgi;

  @override
  Widget build(BuildContext context) {
    final b = bilgi;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Af.soft,
        borderRadius: BorderRadius.circular(Af.radiusField),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, size: 18, color: Af.label),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b == null
                      ? 'Henüz yedek alınmadı'
                      : 'Son yedek ${tamZaman(istanbulSaati(b.alindi))}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFeatures: Af.tabular,
                  ),
                ),
                if (b != null)
                  Text(
                    b.dosyaAdi,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Af.text2),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HataKarti extends StatelessWidget {
  const _HataKarti(this.hata);

  final YedekHatasi hata;

  @override
  Widget build(BuildContext context) {
    final (baslik, aciklama) = switch (hata) {
      YedekHatasi.bozuk => (
        'Bu dosya okunamadı',
        'Ajans Finans yedeği değil ya da bozuk. Verine dokunulmadı.',
      ),
      YedekHatasi.yeniSurum => (
        'Bu yedek daha yeni bir sürümden',
        'Önce uygulamayı güncelle, sonra yeniden dene. Verine dokunulmadı.',
      ),
    };
    return _Kart(
      key: const ValueKey('yedek-hata'),
      uyari: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslik,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Af.warnText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            aciklama,
            style: const TextStyle(fontSize: 12, height: 1.45, color: Af.label),
          ),
        ],
      ),
    );
  }
}

/// Geri yüklemeden önceki onay: yedektekiyle şu anki veri yan yana.
class _GeriYukleOnayi extends StatelessWidget {
  const _GeriYukleOnayi({required this.yedek, required this.simdiki});

  final Yedek yedek;
  final Kayitlar simdiki;

  @override
  Widget build(BuildContext context) {
    final y = yedek.kayitlar;
    final zaman = yedek.alindi == null
        ? 'tarih bilinmiyor'
        : kisaZaman(istanbulSaati(yedek.alindi!));
    return AlertDialog(
      backgroundColor: Af.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Af.radiusCard),
      ),
      title: const Text('Yedek geri yüklensin mi?'),
      titleTextStyle: Theme.of(context).textTheme.titleMedium,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Satir(
            ad: 'Yedekteki',
            deger:
                '$zaman · ${y.takipListesi.length} kalem · ${y.arsiv.length} gün',
          ),
          _Satir(
            ad: 'Şu anki',
            deger:
                '${simdiki.takipListesi.length} kalem · ${simdiki.arsiv.length} gün',
            sonSatir: true,
          ),
          const SizedBox(height: 8),
          const Text(
            'Şu anki verin yedektekiyle değişir. Önce şu anki verinin kopyası '
            'telefonda saklanır.',
            style: TextStyle(fontSize: 13, height: 1.45, color: Af.label),
          ),
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: OutlinedButton.styleFrom(
            foregroundColor: Af.ink,
            minimumSize: const Size(0, Af.touch),
            shape: const StadiumBorder(),
            side: const BorderSide(color: Af.ink, width: 1.5),
          ),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          key: const ValueKey('yedek-onay'),
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: Af.ink,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, Af.touch),
            shape: const StadiumBorder(),
          ),
          child: const Text('Geri yükle'),
        ),
      ],
    );
  }
}
