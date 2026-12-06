# Test kanıtları

6 Aralık 2026 · Kaynak kontrol noktası: `23f9d685f7abefe3dea287116d4bdd358fcc57b4`

Tarihsel yerel raporlar evidence klasörüne özgün içerikleriyle alındı. İki JSON/Markdown çifti yapısal olarak eşleşiyor; toplam altı kayıt var. Eski ECB hatası ve izin engeli silinmedi.

| Kaynak | HTTP | Süre ms | Kayıt | Sonuç |
|---|---:|---:|---:|---|
| TR05 TCMB XML | 200 | 3062 | 22 | KISMİ, şema geçerli |
| G01 Dünya Bankası | 200 | 125 | 2 | KISMİ, şema geçerli |
| N12 FED RSS | 200 | 78 | 20 | KISMİ, şema geçerli |
| N13 ECB RSS | 200 | 859 | 15 | KISMİ, şema geçerli |

Kota başlıkları boş; bağımsız doğruluk bekliyor, piyasa gecikmesi ölçülmedi. 59 kayıt farklı kaynak ve oturumların toplamıdır. ECB 172 ms ağ hatası ile daha sonraki BLOKE ve KISMİ kayıtları birlikte korunur. Önceki sohbette anlatılan 282 ms terminal ölçümü ayrı ham raporla bu pakette doğrulanmadı.

Bu devirde mevcut test_lab.py için Python 3.12.10 ile 9/9 sentetik test geçti; çıktı evidence/synthetic-tests.txt. Yeni canlı bağlantı, responsive, erişilebilirlik veya bağımsız finansal doğruluk testi yapılmadı.
