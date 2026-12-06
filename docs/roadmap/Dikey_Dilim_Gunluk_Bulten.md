# Dikey dilim planı — "Günlük Bülten" V0

Durum: **öneri.** Kullanıcı onayı gerekir. D002'ye göre üretim kodu F0 kapanmadan yazılmaz. Bu plan iki şekilde kullanılabilir: F0.8 mimari kararının canlı kanıtı olarak, ya da F0.9 kapanışından sonraki ilk iş olarak.

## Amaç
Elde zaten doğrulanmış 4 kaynak var (TR05, G01, N12, N13). Bunlarla **uçtan uca çalışan tek bir ekran** yapılacak:

> Her sabah açtığımda, son TCMB kurlarını, Türkiye TÜFE verisini ve FED/ECB'nin son duyurularını tek sayfada, her satırda kaynağı ve veri zamanıyla görüyorum. Dünkü bülteni de arşivden açabiliyorum.

Böylece mimarinin her katmanı küçük ama gerçek bir iş yükü taşıyarak sınanır: adaptör → normalizasyon → SQLite → API → PWA → bülten → arşiv.

## Kapsam

| Var | Yok |
|---|---|
| TCMB gösterge kurları (USD, EUR, GBP + birkaç kur) | BIST, KAP, fonlar (lisans kapısı) |
| Türkiye yıllık TÜFE (Dünya Bankası; dönem yılı ayrı etiketli) | Canlı fiyat iddiası, grafik |
| FED ve ECB'nin son 5 duyurusu (başlık, tarih, bağlantı; tam metin yok) | AI özet, duygu analizi |
| Kaynak sağlığı satırı (son başarı, hata sınıfı) | Kullanıcı hesabı, çoklu kullanıcı |
| Günlük bülten kaydı + arşiv listesi | Takvim modülü, takip listesi |
| Lime Edition, 360–1440 px, açık/koyu tema | Tablet için özel düzen |

## Mimari (aday mimariyle aynı, en küçük hali)
- **Adaptörler (Python):** Laboratuvardaki `schema()` mantığı `fetch / normalize / health` sözleşmesine taşınır. Hata sınıfları, yeniden deneme kuralları ve tarih ayrımı (V1.1) aynen kullanılır.
- **SQLite (WAL):** `source`, `quote`, `news`, `briefing` tabloları (`docs/foundation/06_Veri_Sozlesmesi.md` alt kümesi). Para değerleri Decimal/TEXT, zamanlar UTC.
- **FastAPI:** `GET /v1/briefings/today`, `GET /v1/briefings?limit=30`, `GET /v1/briefings/{date}`, `GET /v1/health/sources`, `POST /v1/briefings/generate`.
- **Zamanlayıcı:** APScheduler, 08:00 Europe/Istanbul. İdempotency anahtarı `local_date + type`; aynı gün yeniden çalışırsa ikinci bülten üretmez.
- **Web:** React + TypeScript + Vite PWA. Tek sayfa ve arşiv listesi. Önbellekte yalnız son bülten JSON'u tutulur (kişisel kapı, D016 değişiklik önerisi).

## Adımlar

| # | İş | Çıktı | Kabul ölçütü |
|---|---|---|---|
| 1 | Monorepo iskeleti, CI (lint + test) | `apps/api`, `apps/web`, `.github/workflows/ci.yml` | Boş projede CI yeşil |
| 2 | Adaptör sözleşmesi + TR05/G01/N12/N13 | `adapters/` + fixture testleri | Lab V1.1 testlerinin eşdeğeri geçer; ağ olmadan fixture ile çalışır |
| 3 | SQLite şeması + Alembic migration | `migrations/0001` | Aynı (kaynak, observed_at) ikinci kez yazılmaz |
| 4 | Bülten motoru (şablon, AI yok) | `briefing` kaydı + kaynak listesi | Eksik kaynak "veri yok" olarak görünür, sıfır olarak değil |
| 5 | FastAPI uçları | OpenAPI | Sözleşme testleri + `request_id` |
| 6 | Bülten ekranı (Lime) | `apps/web` | 360 / 768 / 1440 px'te bütün bölümler okunur; klavye ile gezilebilir |
| 7 | Arşiv + zamanlayıcı | 08:00 işi | Yeniden başlatmada çift bülten oluşmaz; dünkü bülten açılır |
| 8 | Çevrimdışı | Service worker | İnternet kesikken son bülten "çevrimdışı · <saat>" etiketiyle görünür |
| 9 | Kullanıcı kabulü | Ekran görüntüleri + test çıktısı | Kullanıcı onayı |

## Ekran taslağı (Lime Edition, mobil öncelikli)

```
┌─────────────────────────────────────────┐
│ AF  Günlük Bülten · 7 Aralık 2026 Pzt   │  Ink bar
│     Oluşturma 08:00 · 4/4 kaynak sağlıklı│
├─────────────────────────────────────────┤
│ TCMB GÖSTERGE KURLARI     bülten: 06.12 │
│ USD/TRY  …  alış/satış   kaynak: TCMB   │
│ EUR/TRY  …                              │
├─────────────────────────────────────────┤
│ TÜRKİYE TÜFE (yıllık)                   │
│ 2025: %…   yayın: 2026-07-01 · DB       │  dönem ≠ yayın
├─────────────────────────────────────────┤
│ MERKEZ BANKALARI                        │
│ FED · 05.12 · <başlık> ↗                │
│ ECB · 04.12 · <başlık> ↗                │
├─────────────────────────────────────────┤
│ KAYNAK SAĞLIĞI  ● TR05 ● G01 ● N12 ● N13│
│ [Arşiv]                                 │
└─────────────────────────────────────────┘
```

## Neden şimdi?
- F0.8'in "mimari kesinleştirme" sorusuna kâğıt üzerinde değil, çalışan kodla cevap verir.
- Bülten standardının (`11_Bulten_Standardi.md`) en kritik kuralları ilk günden sınanır: kaynak ve zaman gösterimi, eksik veri, idempotency.
- Lisans riski düşük kalır: yalnız resmi ve herkese açık kaynaklar, metadata düzeyi haber, kişisel kullanım.
- İlk sürüm her gün işe yarayan bir araç olur. F3–F6 bu iskeletin üzerine eklenir.

## Açık sorular (kullanıcı kararı)
1. Bu dilim F0.8'in parçası mı olsun, yoksa F0.9 kapanışından sonra mı başlasın?
2. Bülten saati 08:00 kalsın mı?
3. TCMB kurlarında hangi para birimleri görünsün?
