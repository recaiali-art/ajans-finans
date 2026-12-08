# Yol haritası

Her madde ayrı bir PR'dır. Ekran maddelerinde önce tuvalde mobil hali onaylanır,
sonra kodlanır.

## İlk sürüm 0.1.0 (tamamlandı)

Sıra 2026-12-06'da değişti (`kararlar.md` → Yol haritası sırası): önce kayıt katmanı,
sonra kişisel liste, ardından erken bir 0.0.x sürümüyle telefonda gerçek kullanım.

1. **İskelet ve CI:** Flutter projesi (yalnız Android), tema (renk ve yazı tipleri `tasarim.md`'den), alt menü (Özet · Piyasalar · Haberler · Arşiv · Daha; ilk sürümde boş sekmeler "yakında" der), GitHub Actions ile analiz, test ve APK. CI çıktıları `ci-logs` dalına yazılır. Ek: imzalı APK ve telefona kurulum adımları (anahtar GitHub'a konmaz).
2. **Yerel depolama ve veri modeli:** Kurlar, duyurular ve notlar için tek bir kayıt katmanı. Her kayıt kaynağını ve zamanını taşır. Çevrimdışı gösterim, arşiv ve yedek bunun üzerine kurulur; sonradan eklenmez. Kurların mevcut kaydı bu katmana taşınır.
3. **Kurlar:** TCMB XML okuyucu ve testleri. Özet ekranında kur kartları; her kartta kaynak ve bülten tarihi. İnternet yoksa son kayıtlı kur, tarihiyle birlikte gösterilir.
4. **Takip listem:** Kalem ekleme/silme/sıralama ve kısa not. Kur kalemlerinde fiyat görünür; diğer kalemler için karar `kararlar.md` → Bekleyen işler.
5. **Sürüm 0.0.x:** Kurlar ve takip listesiyle ilk APK; telefonda gerçek kullanım başlar. Sonraki maddeler bu deneyime göre gözden geçirilir.
6. **Duyurular:** Önce kaynaklar doğrulanır (FED ve ECB RSS'i yanıt veriyor mu, TCMB için resmi besleme var mı), sonra kodlanır. FED ve ECB RSS okuyucu (TCMB kaynağı bulununca o da). Özet ekranında son duyurular; dokununca tarayıcıda açılır.
7. **Günlük bülten ve arşiv:** "Bugünün gündemini kaydet" ile o günün kurları, duyuruları ve notun tek kayıtta saklanır. Arşiv sekmesinde geçmiş günler açılır. Aynı gün ikinci kez kaydedilirse kayıt güncellenir, çoğalmaz.
8. **Yedek:** Ayarlar'da yedeği dışa aktarma ve geri yükleme (tek JSON dosyası). Veri modeli 2. maddede hazır olduğu için kısa bir iştir.
9. **Sürüm 0.1.0:** CHANGELOG, APK, telefonda deneme.

## Sonra (fikirler, olgunlaşmamış)

- Sabah bildirimi ("Bugünün gündemi hazır")
- Ekonomik takvim
- Gram altın ve diğer referans fiyatlar (ücretsiz, izinli kaynak bulunursa)
- Küçük grafikler (haftalık kur değişimi)

Olgunlaşmamış fikirler Fikir Defteri projesine de yazılabilir.

## Durum

Tamamlanan maddeleri burada işaretle; ayrıntılı geçmiş `CHANGELOG.md` ve `kararlar.md`'de durur.

- [x] Minik Sofra düzenine geçiş (2026-12-06)
- [x] 2. Yerel depolama ve veri modeli (2026-12-06): tek JSON belgesi (sürüm 1) ve tek yazma kapısı; kurlar, duyurular, takip listesi, günlük arşiv. Kur önbelleği taşındı.
- [x] 3. Kurlar (2026-12-06): TCMB okuyucu, kayıt, güncellik kuralı; Özet'te USD, EUR, GBP, CHF kutuları (TCMB satış, alış, bülten tarihi, durum). Aşağı çekince yenilenir.
- [x] 1. İskelet ve CI (2026-12-06): Özet ekranı tuvaldeki başlık, kart ve alt menü düzeniyle; bölümler veri gelene kadar "Yakında" açıklamasıyla durur, sahte sayı yok. İmzalı APK ve telefona kurulum eki 5. maddede yapıldı.
- [x] 4. Takip listem (2026-12-07): kur kalemleri TCMB satışla, kendi kalemleri fiyatsız (ad, not, bağlantı); ekleme, silme (Geri al), sürükleyerek sıralama; Özet'te ilk 3 kalem.
- [x] 5. Sürüm 0.0.x (2026-12-07): v0.0.2 GitHub Releases'ta, kalıcı yayın anahtarıyla imzalı; kurulum adımları `telefona-kurulum.md`. (v0.0.1 geçici anahtarla çıktı, kurulmamalı.)
- [x] 6. Duyurular (2026-12-07): TCMB basın, FED para politikası ve ECB basın beslemeleri; Özet'te son 3 duyuru, "Tümü" ekranında kaynağa göre süzme, dokununca tarayıcı. Kaynak başına hata ve çevrimdışı durumu.
- [x] 7. Günlük bülten ve arşiv (2026-12-08): Özet'teki koyu karttan "Bugünün gündemi" (4 kur, son 7 günün duyuruları, en çok 500 harflik not); elle kayıt, aynı gün güncellenir. Arşiv sekmesinde günler ay ay; geçmiş gün salt okunur.
- [x] 8. Yedek (2026-12-08): Daha sekmesinde dışa aktarma (Android'in Kaydet penceresi) ve geri yükleme (onay, önceki verinin kopyası, Geri al). Bozuk ya da daha yeni sürümün dosyası yüklenmez.
- [x] 9. Sürüm 0.1.0 (2026-12-08): v0.1.0 GitHub Releases'ta, kalıcı yayın anahtarıyla imzalı; 0.0.2'nin üstüne kurulur.
- [ ] Sıradaki: proje sahibiyle "Sonra" listesinden seçilecek.
