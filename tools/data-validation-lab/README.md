# Data Validation Lab V1.1 — F0.7.3 (kabul bekliyor)

Python 3.10+, harici bağımlılık yok. Repo kökünden:
```
cd tools/data-validation-lab
python -B -m unittest -v test_lab.py
python -B lab.py
```
Tarayıcı: http://127.0.0.1:8765/ ; Ctrl+C ile durdurun.
Her sorguda erişim koşullarını kontrol edin. CoinGecko için yalnız yerel COINGECKO_DEMO_API_KEY ortam değişkeni. EVDS ve SEC bloke. Beş sabit HTTPS uç noktası, yönlendirme kapalı, 2 MB sınır, 12 saniye ağ zaman aşımı, localhost Host/Origin/token kontrolleri korunur.
Yeniden deneme varsayılan kapalı; açık ise TIMEOUT/CONNECTION veya 502/503/504 için, Retry-After yoksa 2 saniye sonra en fazla bir ek deneme. 401/403/429, TLS ve diğer hatalar tekrar edilmez. Her deneme ayrı kayıt. Gerçek kota/izin teyidi değildir.
Son 500 temiz metadata kaydı tarayıcı profilinde localStorage ile saklanır; özel mod, depolama engeli veya tarayıcı verilerini temizleme geçmişi etkileyebilir. Ham sağlayıcı içeriği saklanmaz. Eski rapor dosyaları değiştirilmez. JSON ve Markdown V1.1 raporlarını ayrıca saklayın.
Başarı oranı yalnız temel şema başarısıdır; bloke kayıtlar payda dışıdır. Referans dönemi yayın tarihi değildir. Inter yerel font varsa kullanılır, aksi halde sistem fontu.
Kabul: Python testleri, gerçek tarayıcıda 360/768/1440 px, izin kutusu, bloke kaynak, yenileme/yeniden açma, klavye odağı, rapor indirme, hata ve bekleme durumları; yetkili gerçek kaynak denemeleri ayrıca kaydedilmeli. Bu teslimde bunlar henüz çalıştırılmadı. Önceki 9 sentetik test ve dört kaynak bağlantı/şema kanıtı tarihsel kayıttır. Üretim kodu yok.
