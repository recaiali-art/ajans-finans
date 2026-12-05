# Teknik mimari ve açık kararlar

5 Aralık 2026 · Kaynak kontrol noktası: `23f9d685f7abefe3dea287116d4bdd358fcc57b4`

# Teknik mimari
React + TypeScript + Vite PWA; Python FastAPI; SQLite WAL; APScheduler ayrı tek süreç; Playwright, Vitest, Pytest. Öneri niteliğinde.
```mermaid
flowchart LR
 A[Kaynak adaptörleri] --> B[Normalizasyon ve doğrulama]
 B --> C[(SQLite)]
 C --> D[FastAPI]
 D --> E[React PWA]
 C --> F[Bülten motoru]
 F --> C
```
Adaptör sözleşmesi: fetch(request), normalize(raw), health(); timeout, retry, kota, provenance. Para değerleri Decimal, UTC ISO 8601, yerel gösterim Istanbul. SQLite migration Alembic; yedek şema sürümü ve SHA256 manifesti. PWA sadece izinli son verileri önbelleğe alır. API anahtarları .env, istemciye gönderilmez. AI sağlayıcısı opsiyonel; haber içeriği güvenilmeyen veri, komut değildir. Ağ kesilince arşiv okunur; canlı veri iddiası yapılmaz.
## API taslağı
GET /v1/markets, /instruments, /quotes, /news, /events, /briefings, /health/sources; POST /watchlists, /briefings/generate; GET /exports. Sayfalama, filtre, hata kodu ve request_id.
## Repo yapısı
apps/web, apps/api, packages/contracts, adapters, tests, docs, migrations, fixtures, .github/workflows. CI lint/typecheck/unit/integration/e2e/build; sırlar commit edilmez.

## Mevcut uygulama ile aday mimari ayrımı
Çalışan kod bağımsız Python standart kütüphane HTTPServer ve HTML/JavaScript laboratuvarıdır; FastAPI/React/SQLite henüz uygulanmamıştır. Laboratuvar 127.0.0.1:8765'e bağlanır. Sabit kaynak listesi, Host/Origin/token kontrolü, yönlendirme engeli, 12 saniye zaman aşımı, 2 MB yanıt ve 2048 bayt istek sınırı vardır. XML DTD/ENTITY reddedilir. Kalıcı test geçmişi yok; tarayıcı results dizisi oturumluktur. Sunucuya ham veri kaydedilmez.

F0.8 mimariyi kesinleştirecek. Bağımlılık/CVE/SBOM ve üçüncü taraf repo denetimleri açık; bu devir bunları tamamlamaz.
