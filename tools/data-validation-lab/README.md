# Data Validation Lab V1.1 (F0.7.3)

Durum: **uygulandı, kullanıcı yerel kabulü bekliyor.** Üretim kodu değildir. Sıfır API maliyeti korunur.

## Çalıştırma
Python 3.10+ yeterli; ek bağımlılık yok. Antigravity terminalinde repo kökünden:

```
cd tools/data-validation-lab
python -B -m unittest -v test_lab test_lab_v11
python lab.py
```

Tarayıcıda `http://127.0.0.1:8765` adresini aç (`localhost:8765` de çalışır). Windows'ta gerekirse `python` yerine `py` yaz. Durdurmak için Ctrl+C.

- **CoinGecko:** Yerel `COINGECKO_DEMO_API_KEY` ortam değişkeni gerekir (IDE'nin gizli ortam ayarından verilir). Anahtarı sohbete ya da Git'e yazma.
- **EVDS3 ve SEC Atom:** Uç noktalar teyit edilene kadar pasif.
- **İzin kutusu:** Her sorgu için ayrıca işaretlenir. Bu bir hukuki onay yerine geçmez.
- **Port:** `LAB_PORT` ile değiştirilebilir.
- **Geçmiş klasörü:** `LAB_DATA_DIR` ile değiştirilebilir. Varsayılan `lab-data/`; bu klasör Git'e girmez.

## V1.1'de değişenler — 13 madde

| Kod | Ne yapıldı | Test |
|---|---|---|
| BUG-001 | Yol sorgu dizesinden ayrılıyor; `/?utm_source=…` artık 403 vermiyor. Bilinmeyen yol 404 dönüyor. `localhost:8765` de kabul ediliyor. | `test_index_with_tracking_params`, `test_localhost_host_allowed`, `test_unknown_path_404` |
| BUG-002 | ECB dahil her denemenin sonucu (başarı ya da hata sınıfı) kalıcı geçmişe yazılıyor. Kesin neden varsayılmıyor, kanıt birikiyor. | geçmiş + hata sınıfı testleri |
| BUG-003 | Hatalar sınıflara ayrılıyor: DNS / SSL / AĞ_ZAMAN_AŞIMI / AĞ_BAĞLANTI / YÖNLENDİRME / HTTP / BOYUT / XML_DTD / ŞEMA. İstisna metni rapora girmiyor. | `ErrorClassTests` (9 test) |
| BUG-004 | `reference_period` (verinin dönemi), `published_at` (yayın zamanı) ve `age_seconds` (yalnız yayın zamanından) ayrıldı. Dünya Bankası'nın TÜFE yılı artık "yayın zamanı" sayılmıyor; yaş, `lastupdated` alanından hesaplanıyor. Gelecek tarih işaretleniyor. | `DateTests` (6 test) |
| SEC-001 | Host allowlist, Origin, sabit zamanlı token karşılaştırması, 2 KB istek sınırı, yönlendirme kapalı, DTD reddi, sabit uç noktalar korundu. Yeni `/api/*` uçları da token istiyor. | `ServerTests` (9 test) |
| FUNC-001 | `lab-data/history.jsonl` dosyasında kalıcı geçmiş. Yalnız izinli alanlar yazılıyor (allowlist); ham gövde ve anahtar yazılmıyor. Son 5000 kayıt tutuluyor; bozuk satırlar atlanıyor. | `test_history_*`, `test_no_secret_in_history` |
| FUNC-002 | İsteğe bağlı kontrollü yeniden deneme: en fazla 3 deneme, 1 sn ve 2 sn bekleme (+ küçük rastgele gecikme). Yalnız zaman aşımı, bağlantı, DNS ve 5xx hatalarında tekrar edilir. 429'da yalnız `Retry-After` ≤ 10 sn ise tekrar edilir. 401/403/404, şema, boyut, DTD ve yönlendirme hiç tekrar edilmez. | `RetryTests` (7 test) |
| FUNC-003 | Kaynak bazlı istatistikler: örnek sayısı, başarı oranı, medyan ve p95 süre, ortalama kayıt, hata sınıfı dağılımı. 5'ten az örnekte "yetersiz örnek" uyarısı çıkar. Bloke kayıtlar sayılmaz. | `test_stats` |
| FUNC-004 | Sürümlü rapor şeması (`ajans-finans/lab-report@1.1`), tarih damgalı dosya adı, okunabilir Markdown tablosu. Eski kanıtlar `docs/handover/evidence/` altında değişmeden duruyor. | `test_report_is_versioned`, `test_markdown_escapes_pipes` |
| UX-001 | Sonuç kartlarında durum rozeti ve okunur metrikler var. Ham JSON katlanır "Teknik ayrıntı" bölümünde. | tarayıcı kontrolü |
| UX-002 | EVDS3 ve SEC Atom kesik çizgili "Pasif" kart olarak görünüyor; test düğmesi yok. | `test_sources_mark_passive` + tarayıcı |
| UI-001 | Lime Edition paleti (#D3F36A, Ink #111111, Mist #F5F6F2, Soft lime #EAF7C4), Inter tipografisi (yoksa sistem fontu). | tarayıcı kontrolü |
| UI-002 | 360–1440 px uyumlu ızgara ve kaydırılabilir tablolar, 44 px dokunma hedefleri, görünür klavye odağı, `aria-live` duyuruları, açık/koyu sistem teması. | tarayıcı kontrolü (360 / 768 / 1440 px) |

## Rapor şeması değişikliği (1.0 → 1.1)
- `source_date` kaldırıldı. Yerine `reference_period`, `published_at`, `age_basis` ve `date_in_future` geldi.
- Eklenen alanlar: `name`, `lab_version`, `attempts[]`, `retry_enabled`, `error_class`, `blocked_reason`.
- V1.0 raporları geçerli tarihsel kanıt olarak kalır; yeniden yazılmaz.

## Bilinçli sınırlar
- Şema başarısı doğruluk, kota ya da kullanım hakkı kanıtı değildir. Bağımsız doğruluk kontrolü hâlâ manueldir.
- Piyasa gecikmesi ölçülmez. Gerçek kota stres testi yapılmaz.
- Sunucu tek iş parçacıklıdır: yeniden deneme sırasında (en fazla ~3 sn bekleme + 3×12 sn zaman aşımı) diğer istekler sırada bekler. Tek kullanıcılı yerel araç için bu kabul edilebilir.
- Yeni testler ağ kullanmaz (sahte bağlantı). Gerçek kaynak testleri kullanıcının kendi bilgisayarında yapılır.
