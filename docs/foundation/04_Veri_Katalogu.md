# Veri kaynakları kataloğu
| Kaynak | URL | Kapsam | Not |
|---|---|---|---|
| KAP | https://www.kap.org.tr/ | Şirket açıklamaları | Resmi erişim ve kullanım şartı kontrolü |
| TCMB EVDS | https://evds2.tcmb.gov.tr/ | Makro ve kur | Anahtar ve seri sıklığı kontrolü |
| TÜİK | https://data.tuik.gov.tr/ | Türkiye makro | Revizyonları sakla |
| TEFAS | https://www.tefas.gov.tr/ | Fonlar | Erişim ve lisans doğrula |
| FRED | https://fred.stlouisfed.org/ | ABD makro | Seri bazlı haklar |
| ECB | https://data.ecb.europa.eu/ | Avrupa makro | Seri metadatası |
| SEC EDGAR | https://www.sec.gov/edgar | ABD şirket açıklamaları | İstek politikası |
| OpenBB sağlayıcıları | https://github.com/OpenBB-finance/OpenBB | Küresel fiyat | Sağlayıcı bazlı gecikme/kota |
| Yayıncı RSS | Yayıncı bazında doğrulanacak | Haber | Başlık, bağlantı, izinli kısa özet |
## Veri politikası
Resmi kaynak öncelikli; fiyatlarda sağlayıcı ve borsa lisansı kontrol edilir. Gerçek zamanlı olduğu doğrulanmayan veri gecikmeli/bilinmiyor etiketli. Piyasa kapalıyken son kapanış tarihi gösterilir. Kaynak çelişkisi gizlenmez. Kota aşımında önbellek ve exponential backoff; hata halinde son başarılı veri ve uyarı.
