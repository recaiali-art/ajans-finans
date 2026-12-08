# Kararlar

Verilmiş kararlar ve gerekçeleri burada tutulur. Ajanlar, daha önce vazgeçilmiş bir
yolu yeniden önermemek için bu dosyaya bakar. Yeni karar en üste eklenir.

## Bekleyen işler

- **Uygulama kimliği:** CI şimdilik `app.ajansfinans` paket adını kullanıyor. Mağaza yayınından önce proje sahibi onaylayacak; o zamana kadar değiştirmek kolay.

## Verilmiş kararlar

### Yedek (2026-12-08)
- **Proje sahibi onayladı (tuvalde, kartla):** Yedek Daha sekmesindedir. Dışa aktarma Android'in kendi "Kaydet" penceresiyle yapılır (klasörü kişi seçer, dosya adı `ajans-finans-yedek-YYYY-AA-GG.json`). Geri yükleme şu anki verinin yerine geçer; önce yedektekiyle şu anki veri yan yana gösterilip onay alınır, şu anki verinin kopyası telefonda saklanır ve "Geri al" ile dönülebilir.
- **Gerekçe:** Yeni paket gerekmez (Android'in pencereleri kısa bir Kotlin koduyla açılır, dosya izni istenmez); Kaydet penceresinde Google Drive da seçilebilir. Geri al sayesinde yanlış dosya yüklemek zarar vermez.
- **Kurallar:** Yedek, telefondaki kayıt belgesiyle aynı biçimdedir; başına yalnız `uygulama` ve `yedekAlindi` eklenir. Uygulamanın kendi kayıt dosyası da yedek olarak açılır. Daha yeni sürümün yedeği ya da başka/bozuk dosya yüklenmez, veriye dokunulmaz.

### Logo, uygulama simgesi ve açılış ekranı (2026-12-08)
- **Proje sahibi seçti (kartla):** Kendi yüklediği yeni logo kullanılır. Telefon simgesi yazısız, yalnız kart grafiği; önceki lime "A" simgesinin yerini alır. Açılış ekranında ortada grafik, altta "AJANS FİNANS" yazısı (tuvalde A seçeneği).
- **Gerekçe:** Bu düzen Android'in kendi açılış ekranıyla yapılabiliyor, uygulamanın açılışına bekleme eklemiyor. Tam logoyu ortada göstermek ayrı bir ekran ve yaklaşık 1 saniye bekleme isterdi.

### Günlük bülten ve arşiv (2026-12-08)
- **Proje sahibi onayladı (tuvalde, kartla):** Özet'teki koyu kart "Bugünün gündemi" ekranını açar. Kayıt elle yapılır ("Bugünün gündemini kaydet"); kayda o anki USD, EUR, GBP, CHF kurları (TCMB bülten tarihiyle), son 7 günde yayımlanan duyurular ve en çok 500 harflik not girer. Aynı gün yeniden kaydedilirse kayıt güncellenir. Arşiv sekmesinde günler ay ay listelenir; geçmiş gün kaydedildiği haliyle durur, değiştirilmez.
- **Gerekçe:** Merkez bankaları her gün duyuru yayımlamıyor; 7 günlük pencereyle her kayıtta güncel duyurular olur. Yayın zamanı bilinmeyen duyuru hangi güne ait olduğu bilinmediği için bültene girmez.
- **Gün:** Kaydın günü Türkiye takvimiyle belirlenir (UTC+3).

### Duyuru kaynakları ve görünüşü (2026-12-07)
- **Proje sahibi seçti (kartla):** Duyurular üç resmi beslemeden gelir: TCMB basın duyuruları, FED'in yalnız para politikası duyuruları, ECB basın akışı (konuşmalar da içinde). Tuvaldeki "Duyurular — mobil" ve "Duyurular — durumlar" çizimleri onaylandı.
- **Gerekçe:** TCMB'nin resmi beslemesi bulundu ve 2026-12-07'de denendi. FED'in tüm duyurular akışı banka onayları gibi ilgisiz kalemlerle dolu. TCMB'nin ayrı "PPK Kararları" beslemesi Aralık 2025'ten beri güncellenmiyor; faiz kararları basın duyurularında da çıktığı için kullanılmaz.
- **Kurallar:** Başlıklar kaynağın kendi dilinde durur (çeviri yok), İngilizce olanlarda "İngilizce" yazar. Saatler İstanbul saatiyle gösterilir; TCMB saat vermezse yalnız gün yazılır. Bağlantı yalnız kaynağın kendi alan adına gidiyorsa kabul edilir. Bir kaynak indirilemezse onun eski duyuruları tarihleriyle kalır.

### Takip listem (2026-12-07)
- **Proje sahibi onayladı (tuvalde, kartla):** Takip listesine iki tür kalem eklenir: kur (USD, EUR, GBP, CHF; TCMB satış ve bülten tarihiyle) ve "kendi kalemim" (fiyatsız: ad, en çok 80 harflik not, isteğe bağlı http/https bağlantısı). Aynı kur iki kez eklenmez. "Düzenle" ile sürükleyerek sıralanır ve silinir; silince "Geri al" çıkar. Özet'te listenin ilk 3 kalemi görünür, "Tümü" listeyi açar.
- **Gerekçe:** Hisse fiyatı (BIST) için ücretsiz ve izinli kaynak yok; tuvaldeki THYAO/ASELS örnekti. Kendi kalemleri listeyi yine kişisel yapar.
- **Ek paket:** Bağlantıları tarayıcıda açmak için `url_launcher` eklendi.

### Veriler telefonda tek JSON dosyasında (2026-12-06)
- **Proje sahibi seçti (kartla):** Bütün veri (kurlar, duyurular, takip listesi, günlük arşiv) cihazda tek bir JSON dosyasında saklanır. Yeni paket eklenmez; yedek dosyası da aynı biçimdedir.
- **Gerekçe:** Veri az (günde bir bülten, birkaç not). Yedek ve geri yükleme en kolay bu biçimle olur.
- **Vazgeçilen yollar:** SQLite (drift) ve Hive. Arşiv yıllar içinde çok büyürse yeniden düşünülebilir.
- **Kurallar:** Belgede sürüm numarası vardır; eski sürümler (eski yedekler) okunmaya devam eder. Bozuk tek kayıt atlanır, bozuk dosya silinmez (`.bozuk` kopyası alınır). Uygulamanın daha yeni sürümüyle yazılmış dosyanın üzerine eski sürüm yazmaz.

### Yol haritası sırası (2026-12-06)
- **Proje sahibi onayladı:** İlk sürüm sırası şöyle: İskelet ve CI → yerel depolama ve veri modeli (yeni) → Kurlar → Takip listem → erken sürüm 0.0.x → Duyurular → Günlük bülten ve arşiv → Yedek → Sürüm 0.1.0.
- **Gerekçe:** Çevrimdışı gösterim, arşiv ve yedek ortak bir kayıt katmanına dayanır; baştan kurulursa sonradan yamanmaz. Takip listesi uygulamayı kişisel yapan kısım olduğu için öne alındı. Erken sürümle telefonda gerçek kullanım başlar. Duyurularda TCMB kaynağı bulunamadığından önce kaynak doğrulaması yapılır.

### Özet ekranında kur kutuları (2026-12-06)
- **Proje sahibi seçti (kartla):** Kurlar Özet'te 2 sütunlu kutucuklar halinde durur. Kutular USD, EUR, GBP, CHF (bu sırayla). Kutuda büyük yazılan değer TCMB **döviz satış**; altında alış ve bülten tarihi.
- **Proje sahibi onayladı (tuvalde):** Sayılar TCMB gibi 4 ondalık basamakla yazılır. Kutuda durum yazar: "güncel", "bugünkü bekleniyor", "eski bülten" (kırmızı çerçeve) ya da "veri yok" ("—"). Günlük değişim (yüzde) şimdilik gösterilmez; TCMB vermez ve önceki bülten saklanmaz.

### Minik Sofra düzenine geçiş (2026-12-06)
- **Proje sahibi seçti (kartla):** Proje, Minik Sofra'nın çalışma düzeniyle yürür. Kökte `PROJE_KAYDI.md`, `AGENTS.md`, `CLAUDE.md` ve `CHANGELOG.md`; `docs/` altında kararlar, yol haritası, tasarım ve CI belgeleri; `proje-hafizasi` becerisi. Tek kısa ad: `ajans-finans`.
- **Gerekçe:** Önceki düzen (F0.x fazları, onay kapıları, hash mühürleri, 66 kaynaklık matrisler, Antigravity kılavuzu) proje sahibine yorucu geldi ve çalışan bir ürüne ulaşmadı.
- **Eski düzen:** Ana daldan kaldırıldı, `eski-duzen` dalında olduğu gibi saklanıyor. Etiket oluşturma bu ortamda engelli olduğu için etiket yerine dal kullanıldı. Bu düzene ait açık PR #1 kapatıldı. Antigravity kullanılmaz.

### Platform: Flutter, yalnızca Android (2026-12-06)
- **Proje sahibi seçti (kartla):** Minik Sofra gibi Flutter ile, yalnızca Android.
- **Gerekçe:** Minik Sofra'daki akış (tuval onayı → her iş ayrı PR → sürüm ve APK) aynen kullanılır. Uygulama telefonda doğrudan kaynaklara bağlandığı için tarayıcının veri okuma kısıtı (CORS) ortaya çıkmaz ve araya sunucu gerekmez.
- **Vazgeçilen yollar:** Kese gibi React + Capacitor; web/PWA (araya sunucu gerekirdi).

### İlk sürümün (0.1.0) içeriği (2026-12-06)
- **Proje sahibi seçti (kartla):** Özet ekranında dört bölüm: döviz kurları (TCMB), merkez bankası duyuruları, takip listem, günlük not / bülten arşivi.
- **Kapsam dışı (şimdilik):** BIST ve hisse fiyatları, fonlar, ekonomik takvim, grafikler, yapay zekâ özeti, bildirim.

### Tasarım referansı tuvaldir (2026-12-06)
- **Proje sahibi belirtti:** Arayüz tasarımı daha önce tuvalde çizildi; referans o tuvaldir (bağlantı `tasarim.md`). Eski Lime Edition PDF'i ayrıca referans değildir; renkleri tuvalle aynıdır.

### APK kalıcı yayın anahtarıyla imzalanır (2026-12-07)
- **Proje sahibi seçti (kartla):** Yeni sürümler eskinin üstüne kurulsun, telefondaki veri silinmesin diye APK kalıcı bir anahtarla imzalanır. Anahtar proje sahibinde saklanır, GitHub'a yalnız repo sırrı olarak girer (`docs/ci-ve-surum.md`).

## Veri kaynakları (ücretsiz, herkese açık)

| Bölüm | Kaynak | Not |
|---|---|---|
| Döviz kurları | TCMB gösterge kurları XML (`tcmb.gov.tr/kurlar/today.xml`) | İş günlerinde öğleden sonra yayınlanır; hafta sonu son iş gününün kuru gösterilir |
| Duyurular | TCMB basın duyuruları (Atom, `tcmb.gov.tr/.../RSS/Basin+Duyurulari`) | Yalnız başlık, tarih, bağlantı; zaman İstanbul saati |
| Duyurular | FED para politikası RSS (`federalreserve.gov/feeds/press_monetary.xml`) | İngilizce |
| Duyurular | ECB basın RSS (`ecb.europa.eu/rss/press.html`) | İngilizce; konuşmalar da içinde |

Bu kaynaklar eski düzende denenmiş ve yanıt vermiştir. Yeni kaynak eklemek proje sahibinin onayına bağlıdır.
