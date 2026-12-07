# Değişiklik günlüğü

Kullanıcıya görünen her değişiklik buraya yazılır. GitHub Release metni buradan alınır.

## Yayınlanmadı

- Duyurular: Özet'te TCMB, FED (para politikası) ve ECB'nin en yeni 3 duyurusu, kaynağı ve İstanbul saatiyle. "Tümü" ile bütün liste açılır ve kaynağa göre süzülür; dokununca duyurunun resmi sayfası tarayıcıda açılır. İnternet yoksa ya da bir kaynağa ulaşılamazsa son kayıt tarihiyle durur ve bu yazılır. Ekranı aşağı çekince kurlarla birlikte yenilenir.
- Yeni uygulama simgesi: koyu zemin üstünde lime "A".

## 0.0.2 — 2026-12-07

Kalıcı yayın anahtarıyla imzalanan ilk sürüm. Bundan sonraki sürümler bunun üstüne kurulur, verin silinmez. (0.0.1 geçici anahtarla imzalıydı; onu kurduysan önce sil.)

## 0.0.1 — 2026-12-07

İlk deneme sürümü: telefona kurulup gerçek kullanım başlıyor.


- Takip listem: kur (USD, EUR, GBP, CHF) ya da kendi kalemini kısa notuyla ekle. Kurlar TCMB satış fiyatı ve bülten tarihiyle görünür; kendi kalemlerinde fiyat yok, notun ve bağlantın durur. "Düzenle" ile sürükleyerek sırala ya da sil ("Geri al" ile geri gelir). Özet'te listenin ilk 3 kalemi görünür, "Tümü" ile listenin tamamı açılır.
- Özet ekranında döviz kurları: USD, EUR, GBP ve CHF için TCMB satış kuru, altında alış ve bülten tarihi. Bülten gecikirse ya da eskirse kutuda yazar; veri yoksa "—" görünür. Ekranı aşağı çekince kurlar yenilenir.
- İlk iskelet: Özet ekranı (Piyasa özeti, tarih, kur / merkez bankası / takip listesi / bülten bölümleri) ve alt menü (Özet · Piyasalar · Haberler · Arşiv · Daha). Veriler sonraki adımlarda geliyor.
- Proje Minik Sofra'nın çalışma düzenine taşındı: Flutter, yalnızca Android. Eski düzen `eski-duzen` dalında saklanıyor.
