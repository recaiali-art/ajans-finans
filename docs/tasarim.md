# Tasarım dili

## Tasarım tuvali

Arayüzün referansı "Ajans Finans — Arayüz Tasarımı" tuvalidir:
https://claude.ai/artifact/J8pytz4yKjzpEqzPVtxHTZ

- Uygulama Android telefon için yapılır. Tuvalde referans alınacak ekran **"Kontrol merkezi — mobil"** (390 × 844) ekranıdır.
- Masaüstü ekranları (kontrol merkezi, piyasalar, haber merkezi, ekonomik takvim, günlük bülten, arşiv, ayarlar) içerik ve bölüm fikri için referanstır. Her biri telefona uyarlanırken önce tuvalde mobil hali çizilir ve proje sahibi onaylar.
- **Tuval ile kod eşleşmesi:** Görünüşle ilgili her değişiklik önce tuvalde yapılır. Proje sahibi hangi ekranın değiştiğini söyler; ajan o ekranı koddaki karşılığıyla karşılaştırır ve farkı ayrı bir PR ile koda aktarır. Kodda yeni ekran eklenirse tuvale de eklenir.
- Tuvaldeki sayılar (BIST 100, THYAO, gram altın vb.) **örnektir**. Hangi verinin gerçekten gösterileceğini `kararlar.md` içindeki kaynak listesi belirler.

## Renkler (tuvalden, 2026-12-04)

| Rol | Renk | Kullanım |
|---|---|---|
| Vurgu (lime) | `#D3F36A` | Öne çıkan kart, seçili durum, grafik vurgusu; üzerine yalnız koyu yazı |
| Mürekkep | `#111111` | Ana yazı, koyu kartlar (ör. "Günlük bülten hazır"), logo zemini |
| Sayfa zemini | `#E4E4E4` | Mobil ekran arka planı |
| Kart | `#FFFFFF` | Bölüm kartları, alt menü |
| Koyu gri kart | `#5E5E5E` | İkincil öne çıkan kart; üzerine beyaz yazı |
| İkincil yazı | `#555555` | Alt bilgi, zaman, kaynak |
| Soluk yazı | `#616161`, `#A3A3A3` | Koyu zeminde ikincil yazı |
| Çizgi | `#EBEBEB`, `#DDDDDD` | Liste ayırıcı, alt menü üst çizgisi |
| Yükseliş | `#15803D` | Artı değişim |
| Düşüş | `#DC2626` | Eksi değişim; eski veri kutusunun çerçevesi |
| Etiket | `#3D3D3D` | Beyaz kutuda üst ve alt satır |
| Koyu gri üstü yazı | `#E6E6E6` | Koyu gri kutuda ikincil yazı |
| Uyarı yazısı | `#B91C1C` | "eski bülten", "yenilenemedi" |

- Tuvalde vurgu rengi için başka seçenekler de var (`#78D8C5`, `#A9C7FF`, `#F2B880`). Onaylı vurgu **`#D3F36A`**.
- Lime "yükseliş" anlamına gelmez; yükseliş ve düşüş yalnız yeşil/kırmızı ile ve +/− işaretiyle gösterilir.
- Koyu tema şimdilik yok.

## Yazı tipi

- Dosyalar `assets/fonts/` içinde (OFL lisansı yanında). Google Fonts'un değişken yazı tiplerinden sabit kalınlıklara çevrildi.

- Başlıklar ve büyük sayılar: **Inter Tight** (600–700).
- Metin: **Inter** (400–600).
- Sayılar her yerde eşit genişlikli rakamlarla yazılır (tabular).
- Yazı tipleri uygulamaya gömülür; internetten yüklenmez.

## Biçim

- Kart köşeleri: küçük kartta 18 px, bölüm kartında 22–24 px. Düğme ve etiketler hap biçiminde.
- Dokunma alanı en az 44 px, liste satırı en az 56 px.
- Üst kısım: solda koyu kare logo (lime grafik çizgisi), başlık ve "Son güncelleme 12:35 · İstanbul", sağda bildirim düğmesi.
- Özet ızgarası: 2 sütun, 8 px boşluk. Her kutuda ad + durum ("güncel", "kapalı", "15 dk"), büyük sayı, değişim ve zaman.
- Kur kutuları (tuval: "Kur kutusu — durumlar"): ilk kutu lime, ikincisi koyu gri, diğerleri beyaz; renk anlam taşımaz. Eski ya da eksik veride kutu beyaz olur, büyük sayı griye döner.
- Duyurular (tuval: "Duyurular — mobil", "Duyurular — durumlar"): satırda solda 36 px kaynak rozeti (TCMB koyu zemin + lime yazı, FED/ECB gri), iki satıra kadar başlık, altında "kaynak · zaman · İngilizce"; tam listede sağda 32 px dış bağlantı işareti. Süzgeç düğmeleri 44 px hap (seçili koyu). Hata satırları kırmızı yazı ve simgeyle kartın içinde.
- Takip listesi (tuval: "Takip listem — mobil", "Takip listesine ekle — mobil", "Takip listesi — durumlar"): beyaz kartta 56 px satırlar; solda 36 px yuvarlak kısaltma (ilki koyu zemin + lime yazı, diğerleri gri), sağda kurda TCMB satış + bülten günü, kendi kaleminde 44 px bağlantı düğmesi. Ekleme alt sayfası: Kur / Kendi kalemim şeridi, kur seçimi lime hap. Silme düğmesi kırmızı çerçeveli; "Geri al" koyu şerit.
- Günlük bülten ve arşiv (tuval: "Bugünün gündemi — mobil", "Bülten ve arşiv — durumlar", "Arşiv — mobil (günler)", "Arşivdeki gün — mobil"): Özet'in en altında koyu kart (kaydedilmediyse lime "Aç" hapı, kaydedildiyse lime onay işareti). Bülten ekranında durum şeridi, Kurlar tablosu (Döviz · Satış · Alış), Duyurular, "Günün notu" alanı ve 52 px lime "Bugünün gündemini kaydet" düğmesi. Arşivde ay başlıkları ve 64 px gün satırları; solda 44 px gün rozeti (en yeni gün lime). Arşivdeki günde not koyu kartta en üstte.
- Alt menü: beyaz şerit, üstte ince çizgi. Sekmeler: **Özet · Piyasalar · Haberler · Arşiv · Daha**. Seçili sekme koyu, diğerleri gri.
- Örnek veri gösterilen yerde koyu "Örnek veri" hapı bulunur. Uygulamada sahte veri gösterilmez.

## Dil

- Metinler samimi, insan dilinde ve "sen" hitabıyla yazılır ("Bugünün gündemi hazır", "Takip listene ekle"). Resmî "siz" ve makine dili kullanılmaz.
- Sayı biçimi Türkçedir: `44,18`, `10.021,45`, `+%0,34`.

## Logo

- Logo (2026-12-08, proje sahibinin kendi tasarımı): koyu lacivert `#0D151D` zemin, lime-gri üç katmanlı kart, öndeki kartta yükselen yeşil çubuklar, altında "AJANS FİNANS". Asıl dosya: `docs/logo/ajans-finans-logo.png`. Tuval: "Yeni logo — simge ve açılış".
- Uygulama simgesi yazısızdır: yalnız kart grafiği, aynı zemin rengi üstünde.
- Açılış ekranı: zemin `#0D151D`, ortada kart grafiği, altta "AJANS FİNANS" yazısı. Android 12 ve sonrası sistemin açılış ekranıyla, öncesi aynı görünüşte arka plan resmiyle gösterilir; ek bekleme yoktur.
- Uygulama içindeki küçük logo işaretleri (ör. üst kısımdaki koyu kare) bu işte değişmedi.
