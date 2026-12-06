# Karar kaydı

Durum etiketleri: **kesin** (öneri etiketi taşımayan önceki kayıtlar) · **onaylı** (kullanıcı onay tarihi kayıtlı) · **öneri** (henüz kesinleşmedi).
Durum ve aşama kayıtları `PROJECT_STATUS.md` dosyasındadır; burada yalnız kararlar tutulur.
Bekleyen öneriler için toplu değerlendirme: `docs/decisions/Karar_Oturumu_2026-12-06.md`.

## Temel kararlar
- **D001** (kesin): Ajans Finans adı; public depo, kişisel veri ve sırlar hariç.
- **D002** (kesin): F0 tamamlanmadan üretim kodu yok.
- **D003** (kesin): apps/web ve apps/api monorepo yapısı aday olarak korunur; F0.8 kesinleştirir.
- **D004** (kesin): Lisans seçimi F0 denetimine kadar ertelendi.

## Kaynak, araç ve mimari
- **D005** (öneri): OpenBB/OpenBQ tek zorunlu sağlayıcı olmayacak; bağımsız adaptör sözleşmesi.
- **D006** (öneri): borsapy kişisel pilot; veri dağıtımı lisans onayına bağlı.
- **D007** (öneri): Lightweight Charts öncelikli grafik pilotu, atıf zorunlu.
- **D008** (öneri): AI opsiyonel; FinBERT ağırlıkları lisans ve Türkçe test öncesi kullanılmaz.

## Türkiye verisi
- **D009** (öneri): EVDS3 ve TCMB XML resmi çekirdek; takvim izinli aktarım.
- **D010** (öneri): BIST ve KAP otomasyonu sözleşme/entitlement onayına bağlı.
- **D011** (öneri): Ücretsiz başlangıç hedefi; ticari API satın alımı F0.6 onayına bağlı.
- **D012** (öneri): Fon ve metal referans verisi canlı fiyat olarak sunulmaz.

## Küresel veri
- **D013** (öneri): FRED arşiv/AI ve Twelve Basic gösterim izinleri netleşmeden kapalı.
- **D014** (öneri): Dünya Bankası ve CoinGecko Demo öncelikli koşullu pilot; IMF istatistikleri ayrı hak kontrolü.
- **D015** (öneri): Küresel endeks ve ETF, spot ve vadeli, referans ve canlı fiyat ayrılır.
- **D016** (öneri): Kaynak bazlı cache/archive/AI/export hakları varsayılan kapalı; F0.6 onayı gerekir.

## Haber
- **D017** (öneri): Resmi RSS ve izinli metadata öncelikli; ücretli API zorunlu değil.
- **D018** (öneri): Olay kümesi kaynakları korur; ajans kopyaları bağımsız teyit sayılmaz.
- **D019** (öneri): Türkçe hedef-varlık duyarlılığı benchmark öncesi deneysel; AI opsiyonel.
- **D020** (öneri): Haber hakları alan bazlı ve varsayılan kapalı; paywall aşılmaz.

## Maliyet ve haklar
- **D021** (onaylı 2026-12-04): 0 API maliyetli yerel MVP; ücretli planlar ayrı onay.
- **D022** (öneri): Kaynak/plan/alan bazlı deny-by-default; inference ve training ayrı.
- **D023** (öneri): Abonelik bitişi ve hak değişiminde silme/retention denetimi.
- **D024** (öneri): Ticari yayımlama ayrı sözleşme; kod lisansı ve veri hakkı bağımsız.

## Doğrulama ve devir
- **D025** (kesin): F0.7 ortam kaynaklı erişim engeli; gerçek veri doğrulaması olmadan başarılı sayılmaz.
- **F0.7.1** (onaylı): F0.7 kısmi teslim kabulü; bağımsız laboratuvar kaynakları teslim.
- **F0.7.2** (onaylı 2026-12-05, KISMİ): Temel erişim ve şema kabulü; tam doğruluk/hak/kota kabulü değildir.
- **F0.7.3** (onaylı kapsam): Data Validation Lab V1.1, 13 madde.
- **Tasarım** (onaylı): Lime Edition #D3F36A, Inter/Inter Tight; işlevsellik ve UI/UX eş öncelikli.
- **F0.7.4** (öneri): Yerel kabul/regresyon kapısı.

Kaynak sohbet ve onay mesajı kimlikleri: `docs/handover/03_DECISION_REGISTER.md`.
