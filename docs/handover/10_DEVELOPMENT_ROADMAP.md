# Geliştirme yol haritası

5 Aralık 2026 · Kaynak kontrol noktası: `23f9d685f7abefe3dea287116d4bdd358fcc57b4`

Sırada F0.7.3 V1.1 var; uygulanmadı. F0.7.4 yerel kabul/regresyon kontrol noktası öneridir. Ardından F0.8 mimari ve F0.9 fizibilite kapanışı. F1 görsel referans, tasarım sistemi, eksik ekranlar, responsive/koyu tema, prototip ve kullanıcı kabulü olarak ilerler.

# Aşamalı geliştirme
| Faz | Teslim | Çıkış kapısı |
|---|---|---|
| F0 | Repo ve veri lisans denetimi | En az bir TR ve global veri adaptörü için erişim kanıtı |
| F1 | Tasarım sistemi, 6 ekran, responsive prototip | Kullanıcı görsel onayı |
| F2 | API, SQLite, fixture, veri adaptörleri | Veri doğrulama ve hata testleri |
| F3 | Piyasa ekranı, takip listesi, grafik | Gerçek veri/fixture ayrımı |
| F4 | Haber ve takvim | Dedup, kaynak, saat doğruluğu |
| F5 | Bülten ve arşiv | Kaynaklı rapor, 08:00 zamanlama |
| F6 | Offline PWA, yedek ve dışa aktarım | Geri yükleme ve offline test |
| F7 | Fonlar, temel/teknik analiz | Hesap ve lisans doğrulama |
| F8 | Portföy, alarm, opsiyonel AI | Güvenlik, regresyon ve kullanıcı onayı |
MVP: F0–F6. Her faz için bağımsız sürüm, changelog, test çıktısı. Tahmini süre verilmedi; veri erişimi belirsiz.
