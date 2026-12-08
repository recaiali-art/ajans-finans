# ajans-finans · proje kartı

Son güncelleme: 2026-12-08

Kişisel finans gündemini her sabah tek ekranda takip etmek için çevrimdışı çalışabilen
Android uygulaması (Flutter). Ekranda döviz kurları, merkez bankası duyuruları, kişisel
takip listesi ve günlük bülten arşivi yer alır. Bu kart proje sahibinin giriş kapısıdır;
ayrıntılar `docs/` altındadır.

## Linkler

| Yer | Durum | Adres |
| --- | --- | --- |
| GitHub reposu | Var (açık) | https://github.com/recaiali-art/ajans-finans |
| Bilgisayar klasörü | Kurulacak | `Desktop\claude\Projeler\ajans-finans` (bu reponun klonu) |
| Drive klasörü | Açılacak | `ajans-finans` (logo, APK'lar, ekran görüntüleri) |
| Claude Projesi | Açılacak | `ajans-finans` (bilgi bankası: PROJE_KAYDI, AGENTS, kararlar, tasarim, yol-haritasi) |
| Tasarım tuvali | Var | "Ajans Finans — Arayüz Tasarımı": https://claude.ai/artifact/J8pytz4yKjzpEqzPVtxHTZ |

Eski düzen (F0 fazları, araştırma belgeleri, Python laboratuvarı, Lime Edition PDF)
`eski-duzen` dalında olduğu gibi duruyor. Referans değildir; gerekirse oradan bakılır.

## Şu an neredeyiz

- 2026-12-06: Proje, Minik Sofra'nın çalışma düzenine taşındı (proje sahibi kartlarla seçti). Flutter, yalnızca Android. Eski düzen `eski-duzen` dalına alındı ve ana daldan kaldırıldı.
- 2026-12-06: Flutter iskeleti ve CI kuruldu (yol haritası 1. madde): tema, Inter/Inter Tight yazı tipleri, alt menü, boş durumlu Özet ekranı, testler, APK.
- 2026-12-06: Kurlar maddesinin arka tarafı yazıldı ve birleşti (PR #4).
- 2026-12-06: Kur kutuları tuvalde onaylandı ve koda aktarıldı (USD, EUR, GBP, CHF; büyük değer TCMB satış). Sıradaki madde: duyurular.
- 2026-12-06: Yol haritası yeniden sıralandı: önce yerel depolama ve veri modeli, sonra takip listesi ve erken sürüm 0.0.x; duyurular sonra. Sıradaki madde: yerel depolama ve veri modeli.
- 2026-12-06: Yerel depolama ve veri modeli yazıldı (PR #7): veriler telefonda tek JSON dosyasında (proje sahibi kartla seçti). Kur kaydı bu düzene taşındı. Sıradaki madde: takip listem.
- 2026-12-07: Takip listem tuvalde onaylandı ve kodlandı: kurlar TCMB satışla, kendi kalemlerin fiyatsız (not + bağlantı); Özet'te ilk 3 kalem. Sıradaki madde: sürüm 0.0.x.
- 2026-12-07: İlk deneme sürümü 0.0.2 çıktı (GitHub Releases); kalıcı yayın anahtarıyla imzalı, telefona kurulum adımları `docs/telefona-kurulum.md`. Sıradaki madde: duyurular.
- 2026-12-07: Duyurular tuvalde onaylandı ve kodlandı (PR #15): TCMB basın, FED para politikası, ECB basın; Özet'te son 3 duyuru, "Tümü" ekranında süzme. Sıradaki madde: günlük bülten ve arşiv.
- 2026-12-08: Günlük bülten ve arşiv tuvalde onaylandı ve kodlandı: "Bugünün gündemi" ekranı (4 kur, son 7 günün duyuruları, not), elle kayıt, aynı gün güncellenir; Arşiv sekmesinde günler. Sıradaki madde: yedek.
- 2026-12-08: Yedek tuvalde onaylandı ve kodlandı: Daha sekmesinde yedeği dışa aktarma (Android'in Kaydet penceresi) ve geri yükleme (onay, Geri al). Sıradaki madde: sürüm 0.1.0.
- 2026-12-08: Sürüm 0.1.0 çıktı (GitHub Releases); ilk sürümün tüm maddeleri bitti. Sıradaki iş proje sahibiyle seçilecek.

## Ayrıntılar nerede

| Konu | Dosya |
| --- | --- |
| Kararlar ve bekleyen işler | `docs/kararlar.md` |
| Yol haritası | `docs/yol-haritasi.md` |
| Renkler, yazı tipi, tuval | `docs/tasarim.md` |
| Derleme ve sürüm çıkarma | `docs/ci-ve-surum.md` |
| Telefona kurulum | `docs/telefona-kurulum.md` |
| Sürüm notları | `CHANGELOG.md` |

## Güvenlik notu

İmza anahtarı (keystore) ve olası API anahtarları **GitHub'a asla konmaz.** Repo açık
(public) olduğu için buna ayrıca dikkat et.
