# Antigravity IDE çalışma kılavuzu

6 Aralık 2026 · Kaynak kontrol noktası: `23f9d685f7abefe3dea287116d4bdd358fcc57b4`

1. Mevcut ajans-finans proje klasörünü açın; yeniden kurulum veya yeniden klonlama gerekli değildir.
2. Terminalde git status --short ve git log -1 --oneline ile değişiklikleri kontrol edin. Yerel değişiklik varsa silmeyin.
3. Devir arşivini ayrı klasörde saklayın. Kaynak ZIP hashini Get-FileHash -Algorithm SHA256 ile doğrulayın.
4. Laboratuvar için tools/data-validation-lab klasörüne geçin. python -B -m unittest -v test_lab.py komutuyla mevcut sentetik testleri çalıştırabilirsiniz; kanıt pakette mevcut olduğundan sırf devir için tekrar şart değildir.
5. Yerel çalışma gerektiğinde python lab.py komutunu kullanın ve http://127.0.0.1:8765/ adresini açın. Sunucu yalnız yerel arabirimde kalmalı. Durdurmak için Ctrl+C.
6. Dış kaynak testi yalnız izin ve uç nokta teyidiyle yapılır. Bu devirde canlı testleri tekrar etmeyin. Anahtarları sohbet veya Git'e yazmayın.
7. JSON/Markdown raporlarını tarihli adlarla saklayın; ECB hatası gibi eski kanıtları silmeyin. Mevcut V1.0 geçmişi sayfa yenilenince kaybolur.
8. F0.7.3 için ayrı geliştirme dalı kullanın, 13 maddeyi ve regresyon testlerini takip edin. Devir belgelerindeki aday mimariyi uygulanmış kabul etmeyin.
9. Kod, test, durum belgeleri ve karar kaydını birlikte inceleyin; yeni faz kapanışında kullanıcı kabulünü kaydedin. Gizli dosyaları paketlemeyin; git archive yalnız izlenen dosyaları aldığı için izlenen sırları ayrıca tarayın.
