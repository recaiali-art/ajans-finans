# Değişiklik günlüğü

Kullanıcıya görünen her değişiklik buraya yazılır. GitHub Release metni buradan alınır.

## Yayınlanmadı

## 0.1.0 — 2026-12-08

İlk tam sürüm: kurlar, merkez bankası duyuruları, takip listen, günlük bülten ve arşiv, yedek. 0.0.2'nin üstüne kurulur, verin silinmez.

- Yedek: Daha sekmesinde "Yedeği dışa aktar" takip listesini, notları ve arşivi tek bir dosyaya yazar; dosyayı Android'in Kaydet penceresinde istediğin klasöre (İndirilenler, Google Drive) kaydedersin. "Yedekten geri yükle" seçtiğin yedeği, önce yedektekiyle şu anki veriyi yan yana gösterip onay alarak yükler; ardından çıkan "Geri al" ile önceki verine dönebilirsin. Okunamayan ya da daha yeni sürümden gelen dosyada verine dokunulmaz ve bu yazılır. Daha sekmesinde uygulamanın sürümü de görünür.
- Günlük bülten ve arşiv: Özet'teki koyu "Bugünün gündemi" kartı o anki kurları (USD, EUR, GBP, CHF), son 7 günün duyurularını ve günün notunu tek ekranda gösterir. "Bugünün gündemini kaydet" ile o gün Arşiv'e geçer; aynı gün yeniden kaydedersen kayıt güncellenir, ikinci kayıt açılmaz. Arşiv sekmesinde günler ay ay listelenir; bir güne dokununca kaydedildiği haliyle açılır, internet gerekmez. Kur ya da duyuru yoksa sıfır değil "—" ve açıklama görünür.
- Duyurular: Özet'te TCMB, FED (para politikası) ve ECB'nin en yeni 3 duyurusu, kaynağı ve İstanbul saatiyle. "Tümü" ile bütün liste açılır ve kaynağa göre süzülür; dokununca duyurunun resmi sayfası tarayıcıda açılır. İnternet yoksa ya da bir kaynağa ulaşılamazsa son kayıt tarihiyle durur ve bu yazılır. Ekranı aşağı çekince kurlarla birlikte yenilenir.
- Yeni logo: uygulama simgesi koyu lacivert zemin üstünde lime-gri üç katmanlı kart ve yükselen yeşil çubuklar. Uygulama açılırken aynı zeminde ortada bu grafik, altta "AJANS FİNANS" yazısı görünür.

## 0.0.2 — 2026-12-07

Kalıcı yayın anahtarıyla imzalanan ilk sürüm. Bundan sonraki sürümler bunun üstüne kurulur, verin silinmez. (0.0.1 geçici anahtarla imzalıydı; onu kurduysan önce sil.)

## 0.0.1 — 2026-12-07

İlk deneme sürümü: telefona kurulup gerçek kullanım başlıyor.


- Takip listem: kur (USD, EUR, GBP, CHF) ya da kendi kalemini kısa notuyla ekle. Kurlar TCMB satış fiyatı ve bülten tarihiyle görünür; kendi kalemlerinde fiyat yok, notun ve bağlantın durur. "Düzenle" ile sürükleyerek sırala ya da sil ("Geri al" ile geri gelir). Özet'te listenin ilk 3 kalemi görünür, "Tümü" ile listenin tamamı açılır.
- Özet ekranında döviz kurları: USD, EUR, GBP ve CHF için TCMB satış kuru, altında alış ve bülten tarihi. Bülten gecikirse ya da eskirse kutuda yazar; veri yoksa "—" görünür. Ekranı aşağı çekince kurlar yenilenir.
- İlk iskelet: Özet ekranı (Piyasa özeti, tarih, kur / merkez bankası / takip listesi / bülten bölümleri) ve alt menü (Özet · Piyasalar · Haberler · Arşiv · Daha). Veriler sonraki adımlarda geliyor.
- Proje Minik Sofra'nın çalışma düzenine taşındı: Flutter, yalnızca Android. Eski düzen `eski-duzen` dalında saklanıyor.
