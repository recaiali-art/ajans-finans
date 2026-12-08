import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/bulten.dart';
import '../../state/bulten_denetleyici.dart';
import '../../state/duyuru_denetleyici.dart';
import '../../state/kur_denetleyici.dart';
import '../theme.dart';
import '../widgets/bulten_bolumleri.dart';

/// "Bugünün gündemi" ekranı (tuval: "Bugünün gündemi — mobil"). Özet'teki
/// koyu karttan açılır. O anki kurlar, son 7 günün duyuruları ve günün notu
/// "Bugünün gündemini kaydet" ile arşive geçer; aynı gün yeniden kaydedilirse
/// kayıt güncellenir.
class BugununGundemiEkrani extends StatefulWidget {
  const BugununGundemiEkrani({
    super.key,
    required this.bulten,
    required this.kurlar,
    required this.duyurular,
    required this.altMenu,
    this.now,
  });

  final BultenDenetleyici bulten;
  final KurDenetleyici kurlar;
  final DuyuruDenetleyici duyurular;

  /// Ana kabuktaki alt menü (Özet seçili).
  final Widget altMenu;

  /// Testlerde sabit tarih verilebilir.
  final DateTime? now;

  @override
  State<BugununGundemiEkrani> createState() => _BugununGundemiEkraniState();
}

class _BugununGundemiEkraniState extends State<BugununGundemiEkrani> {
  late final TextEditingController _not = TextEditingController(
    text: widget.bulten.bugunku?.not ?? '',
  );

  @override
  void dispose() {
    _not.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    FocusScope.of(context).unfocus();
    await widget.bulten.kaydet(
      kurBulteni: widget.kurlar.bulten,
      duyurular: widget.duyurular.duyurular,
      not: _not.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Bugünün gündemi Arşiv'e kaydedildi.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final simdi = widget.now ?? DateTime.now();
    return Scaffold(
      bottomNavigationBar: widget.altMenu,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.bulten,
            widget.kurlar,
            widget.duyurular,
          ]),
          builder: (context, _) {
            final b = widget.bulten;
            final bugunku = b.bugunku;
            return ListView(
              key: const ValueKey('bulten-liste'),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                GeriBaslik(
                  baslik: 'Bugünün gündemi',
                  altYazi: '${tamTarih(istanbulGunu(simdi))} · İstanbul',
                  geriEtiketi: "Özet'e dön",
                ),
                const SizedBox(height: 12),
                _Durum(
                  kaydedildi: bugunku != null,
                  baslik: bugunku != null
                      ? "Arşiv'e kaydedildi"
                      : 'Bugün henüz kaydedilmedi',
                  altYazi: bugunku != null
                      ? 'Kayıt ${kisaZaman(istanbulSaati(bugunku.kaydedildi))}'
                            ' · yeniden kaydedersen güncellenir'
                      : _oncekiYazi(b),
                ),
                const SizedBox(height: 12),
                BultenKurKarti(
                  bulten: bultenKurlari(widget.kurlar.bulten),
                  alindiYaz: true,
                  bosMetin:
                      "Henüz kur alınmadı. Özet'te ekranı aşağı çekip yenile.",
                ),
                const SizedBox(height: 12),
                BultenDuyuruKarti(
                  duyurular: bultenDuyurulari(
                    widget.duyurular.duyurular,
                    simdi,
                  ),
                  altYazi:
                      'Son $bultenDuyuruGunu günde yayımlananlar · TCMB · FED · ECB',
                  bosMetin: 'Son $bultenDuyuruGunu günde kayıtlı duyuru yok.',
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Af.card,
                    borderRadius: BorderRadius.circular(Af.radiusCard),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Günün notu', style: tema.titleMedium),
                      const SizedBox(height: 8),
                      TextField(
                        key: const ValueKey('gunun-notu'),
                        controller: _not,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: notSiniri,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(fontSize: 14, height: 1.45),
                        decoration: InputDecoration(
                          hintText: 'Bugün aklında kalanı yaz (isteğe bağlı)',
                          hintStyle: const TextStyle(color: Af.muted),
                          filled: true,
                          fillColor: Af.soft,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(Af.radiusField),
                            borderSide: const BorderSide(color: Af.navLine),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(Af.radiusField),
                            borderSide: const BorderSide(color: Af.navLine),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(Af.radiusField),
                            borderSide: const BorderSide(color: Af.ink),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('bulten-kaydet'),
                  onPressed: b.kaydediliyor ? null : _kaydet,
                  style: FilledButton.styleFrom(
                    backgroundColor: Af.lime,
                    foregroundColor: Af.ink,
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: Af.body,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(
                    bugunku != null
                        ? 'Kaydı güncelle'
                        : 'Bugünün gündemini kaydet',
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    "Kaydedince bu ekrandaki kurlar, duyurular ve notun Arşiv'e "
                    'o günün kaydı olarak geçer. Aynı gün yeniden kaydedersen '
                    'kayıt güncellenir, ikinci kayıt açılmaz. Bilgilendirme '
                    'amaçlıdır, al/sat tavsiyesi değildir.',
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

  String _oncekiYazi(BultenDenetleyici b) {
    final o = b.oncekiKayit;
    if (o == null) return 'Arşivin henüz boş';
    return 'Arşivde son kayıt ${bultenGunuYazi(o.gun)} '
        '(${gunAdlari[o.gun.weekday - 1]})';
  }
}

class _Durum extends StatelessWidget {
  const _Durum({
    required this.kaydedildi,
    required this.baslik,
    required this.altYazi,
  });

  final bool kaydedildi;
  final String baslik;
  final String altYazi;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const ValueKey('bulten-durum'),
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Af.card,
          borderRadius: BorderRadius.circular(Af.radiusSmall),
        ),
        child: Row(
          children: [
            Icon(
              kaydedildi ? Icons.check : Icons.schedule,
              size: 20,
              color: kaydedildi ? Af.up : Af.text2,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    baslik,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Af.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    altYazi,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Af.label,
                      fontFeatures: Af.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
