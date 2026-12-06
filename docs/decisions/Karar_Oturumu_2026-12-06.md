# Karar oturumu — 6 Aralık 2026

Bu tabloda 19 öneri karar (D005–D020, D022–D024) bir arada. Her biri için kısa açıklama, Claude'un önerisi ve gerekçesi var. **Hiçbiri kullanıcı işaretlemeden onaylı sayılmaz.** Son sütuna kendi kararını yaz (Onay / Değişiklik / Ret / Ertele). Ardından `DECISIONS.md` güncellenir.

Bu belge hukuki görüş değildir. Kaynak şartları 4 Aralık 2026 araştırmasına dayanır.

## Ana fikir: iki ayrı kapı
Kararların çoğu "veriyi başkasına gösterirsem ya da dağıtırsam" sorusuyla ilgili. Ajans Finans ise şu an **tek kullanıcılı, yerel ve kişisel** bir araç (D021). Bu yüzden şunu öneriyorum:

- **Kişisel kullanım kapısı:** Resmi ve herkese açık kaynakları kendi bilgisayarında, şartlarına uyarak okumak. Bugün açılabilir.
- **Paylaşım/yayın kapısı:** Uygulamayı başkasına açmak, veri dağıtmak, ticari kullanım. Lisans ve hukuki teyit gelmeden kapalı kalır.

Bu ayrım kabul edilirse aşağıdaki kararların çoğu "kişisel kapı için onay, paylaşım kapısı için mevcut kısıt aynen geçerli" diye kapanır.

## Tablo

| Kod | Ne diyor (sade) | Öneri | Gerekçe | Kararın |
|---|---|---|---|---|
| D005 | OpenBB tek sağlayıcı olmayacak; her kaynak kendi adaptörüyle bağlanacak | **Onay** | Laboratuvar zaten bu modeli kullanıyor. Tek bir kütüphaneye bağımlı kalmamak doğru. | |
| D006 | borsapy yalnız kişisel denemede kullanılır, veri dağıtılmaz | **Onay** | Kütüphanenin kendisi de kişisel/eğitim uyarısı taşıyor. Kişisel kapıya tam uyuyor. | |
| D007 | Grafik için önce Lightweight Charts; TradingView atfı zorunlu | **Onay** | Apache-2.0, hafif, finans grafikleri için standart. Atıf kolay bir yükümlülük. | |
| D008 | AI opsiyonel; FinBERT ağırlıkları test edilmeden kullanılmaz | **Onay** | MVP'de AI gerekmiyor. Türkçe başarımı da kanıtlanmadı. | |
| D009 | Türkiye çekirdeği: EVDS3 + TCMB XML; takvim izinli aktarım | **Onay** | TCMB XML zaten doğrulandı (HTTP 200, şema geçti). EVDS3 için uç nokta teyidi gerekiyor. | |
| D010 | BIST ve KAP otomasyonu sözleşme olmadan yapılmaz | **Onay** | En net lisans riski burada. Kısıt kişisel kapıda da kalmalı. | |
| D011 | Ücretsiz başlangıç; ücretli API alımı ayrı onaya bağlı | **Onay (D021 ile birleştir)** | D021 bunu zaten kapsıyor. Tek karar olarak tutmak sadeleştirir. | |
| D012 | Fon ve metal referans verisi "canlı fiyat" diye gösterilmez | **Onay** | Doğruluk ilkesinin doğrudan sonucu. Arayüzde "referans · tarih" etiketi yeter. | |
| D013 | FRED'in arşiv ve AI izinleri netleşene kadar FRED kapalı | **Değişiklik** | FRED canlı okuma kişisel kapıda açılabilir; arşiv ve AI kısıtı kalır. Mümkünse serinin asıl üreticisi (BLS, BEA vb.) tercih edilir. Twelve Basic ekranda gösterim izni vermediği için kapalı kalır. | |
| D014 | Dünya Bankası ve CoinGecko Demo öncelikli pilot | **Onay** | Dünya Bankası doğrulandı. CoinGecko için yalnız yerel anahtar testi eksik. | |
| D015 | Endeks/ETF, spot/vadeli, referans/canlı fiyat ayrı tutulur | **Onay** | Veri sözleşmesinde `price_type` alanı zaten var. Maliyeti yok. | |
| D016 | Önbellek, arşiv, AI ve dışa aktarım hakları varsayılan kapalı | **Değişiklik** | Kişisel kapıda, resmi kaynaklar için yerel önbellek ve kişisel arşiv açık olsun (bülten arşivi ürünün kalbi). Dışa aktarım ve AI kapalı kalır. | |
| D017 | Haberde resmi RSS ve izinli metadata öncelikli | **Onay** | FED ve ECB RSS doğrulandı. Ücretli haber API'sine gerek yok. | |
| D018 | Ajans kopyaları bağımsız teyit sayılmaz | **Onay** | F4 haber kümelemede doğruluk için önemli. | |
| D019 | Türkçe duygu analizi deneysel; AI opsiyonel | **Ertele (F8)** | MVP kapsamında değil. F8'e kadar karar gerektirmiyor. | |
| D020 | Haber hakları alan bazlı, varsayılan kapalı; paywall aşılmaz | **Onay** | Kişisel kapıda başlık, bağlantı ve tarih (metadata) yeterli. Tam metin saklanmaz. | |
| D022 | Her kaynak/plan/alan için varsayılan ret; AI çıkarım ve eğitim ayrı | **Onay (sadeleştirerek)** | İlke doğru. Uygulamada laboratuvardaki gibi kaynak başına bir izin satırı yeterli. | |
| D023 | Abonelik bitince silme/saklama denetimi | **Ertele** | Sıfır maliyetli MVP'de abonelik yok. İlk ücretli plan alınırsa yeniden açılır. | |
| D024 | Ticari yayın ayrı sözleşme; kod lisansı ≠ veri hakkı | **Onay** | Paylaşım kapısının tanımı bu. Değişmez ilke olarak kalmalı. | |

## Özet
- **Onay:** 13 (D005–D010, D012, D014, D015, D017, D018, D020, D024)
- **Birleştirerek / sadeleştirerek onay:** 2 (D011 → D021'e, D022)
- **Değişiklik:** 2 (D013, D016) — kişisel kapı için daha esnek
- **Ertele:** 2 (D019, D023)

Toplam: 19 karar.

Öneriler kabul edilirse F0'daki açık işlerin büyük kısmı "paylaşım kapısı" başlığı altına taşınır. Dikey dilim (`docs/roadmap/Dikey_Dilim_Gunluk_Bulten.md`) de kişisel kapıda hemen başlayabilir.
