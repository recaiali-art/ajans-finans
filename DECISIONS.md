## Devir paketi tamamlandı — 2026-12-06
- Özgün Ajans_Finans_Lime_Edition_V1.0.pdf docs/handover/design/ altında eklendi; 12 sayfa incelendi.
- Palet doğrulandı: #D3F36A, Ink #111111, Mist #F5F6F2. Önceki PDF eksikliği ve renk belirsizliği kapandı.
- 15 devir belgesi, 66 kaynak kaydı, eski/yeni test kanıtları, kaynak ZIP yedeği ve başlangıç promptu yerel nihai pakette mevcut.
- Kaynak kodu değişmedi. F0.7.2 kısmi kabul; F0.7.3 kapsamı onaylı ancak uygulanmadı. Üretim uygulaması geliştirilmedi.
- PDF'deki örnek finansal/lisans verileri gerçek doğrulama değildir. Takvim sağ sütun kırpılması F1 takip maddesidir.
- Önceki kayıtlar tarihsel durumdur; güncel devir sonucu bu bölümde ve docs/handover/GITHUB_DELIVERY.json içindedir.

## Önceki kayıtlar (tarihsel)

# Karar kaydı
- D001: Ajans Finans adı; public depo, kişisel veri ve sırlar hariç.
- D002: F0 tamamlanmadan üretim kodu yok.
- D003: Başlangıç mimarisindeki apps/web ve apps/api monorepo yapısı aday olarak korunur; F0.8 kesinleştirir.
- D004: Lisans seçimi F0 denetimine kadar ertelendi.
- D005 (öneri): OpenBB/OpenBQ tek zorunlu sağlayıcı olmayacak; bağımsız adaptör sözleşmesi.
- D006 (öneri): borsapy kişisel pilot; veri dağıtımı lisans onayına bağlı.
- D007 (öneri): Lightweight Charts öncelikli grafik pilotu, atıf zorunlu.
- D008 (öneri): AI opsiyonel, FinBERT ağırlıkları lisans ve Türkçe test öncesi kullanılmaz.

- D009 (öneri): EVDS3 ve TCMB XML resmi çekirdek; takvim izinli aktarım.
- D010 (öneri): BIST ve KAP otomasyonu sözleşme/entitlement onayına bağlı.
- D011 (öneri): Ücretsiz başlangıç hedefi, ticari API satın alımı F0.6 onayına bağlı.
- D012 (öneri): Fon ve metal referans verisi canlı fiyat olarak sunulmaz.

- D013 (öneri): FRED arşiv/AI ve Twelve Basic gösterim izinleri netleşmeden kapalı.
- D014 (öneri): Dünya Bankası ve CoinGecko Demo öncelikli koşullu pilot; IMF istatistikleri ayrı hak kontrolü.
- D015 (öneri): Küresel endeks ve ETF, spot ve vadeli, referans ve canlı fiyat ayrılır.
- D016 (öneri): Kaynak bazlı cache/archive/AI/export hakları varsayılan kapalı; F0.6 onayı gerekir.

- D017 (öneri): Resmi RSS ve izinli metadata öncelikli; ücretli API zorunlu değil.
- D018 (öneri): Olay kümesi kaynakları korur; ajans kopyaları bağımsız teyit sayılmaz.
- D019 (öneri): Türkçe hedef-varlık duyarlılığı benchmark öncesi deneysel; AI opsiyonel.
- D020 (öneri): Haber hakları alan bazlı ve varsayılan kapalı; paywall aşılmaz.

- D021 (kullanıcı onaylı 2026-12-04): 0 API maliyetli yerel MVP; ücretli planlar ayrı onay.
- D022 (öneri): Kaynak/plan/alan bazlı deny-by-default, inference ve training ayrı.
- D023 (öneri): Abonelik bitişi ve hak değişiminde silme/retention denetimi.
- D024 (öneri): Ticari yayımlama ayrı sözleşme; kod lisansı ve veri hakkı bağımsız.

- D025: F0.7 ortam kaynaklı erişim engeli; gerçek veri doğrulaması olmadan başarılı sayılmaz. Yeniden test gerekli.

- F0.7.1: F0.7 kısmi teslim kullanıcı kabulü; bağımsız laboratuvar kaynakları teslim, yerel çalıştırma ve gerçek veri doğrulaması bekliyor. Önceki açık maddeler korunur.


## Devir kontrol noktası — 2026-12-05
- F0.7.2 yerel kabulü kullanıcı tarafından KISMİ olarak onaylandı.
- Kanıt: TR05/G01/N12/N13 HTTP 200 ve temel şema başarısı; bağımsız doğruluk, kota ve nihai haklar açık.
- F0.7.3 Data Validation Lab V1.1: 13 maddelik kapsam onaylı, henüz uygulanmadı. Üretim uygulaması yok.
- Kaynak ZIP SHA256 doğrulandı; 66 ID üç matriste eşleşti; 9/9 mevcut sentetik test geçti.
- Lime Edition #D3F36A onaylı. Eski temel tasarım paleti güncel referans değildir; özgün PDF henüz devir paketine alınamadı, ikincil nötr renk farkları açık.
- Devir paketi KOŞULLU; özgün tasarım PDF'i eksik olduğu için nihai kabul tamamlanmadı.
- Kullanıcının açık yayın onayıyla 15 devir belgesi docs/handover/ ve test kanıtları docs/handover/evidence/ altında depoya eklendi. Özgün tasarım PDF’i hâlâ eksik; devir koşullu.

F0.7.4 regresyon kabul kapısı öneri olarak kalır. Önceki öneri kararlar bu devirle onaylıya dönüştürülmez.
