# Proje durumu

## Güncel durum — 2026-12-06
- **Faz:** F0 (veri ve lisans fizibilitesi). Üretim uygulaması yok.
- **F0.7.2:** Kullanıcı tarafından KISMİ kabul (2026-12-05). TR05 / G01 / N12 / N13 için HTTP 200 ve temel şema başarısı var; bağımsız doğruluk, kota ve nihai kullanım hakları açık.
- **F0.7.3 Data Validation Lab V1.1:** 13 maddelik kapsam onaylı. Uygulama `f0.7.3-lab-v1.1-ve-belge-duzeni` dalında hazırlandı; **kullanıcı yerel kabulü bekliyor.** Ayrıntı: `tools/data-validation-lab/README.md`.
- **Tasarım:** Lime Edition V1.0 onaylı; özgün PDF `docs/handover/design/` altında. Palet: #D3F36A, Ink #111111, Mist #F5F6F2.
- **Devir paketi:** Tamamlandı (2026-12-06). 15 devir belgesi ve test kanıtları `docs/handover/` altında; dosyalar `SHA256SUMS.txt` ile mühürlü, değiştirilmez.
- **Karar bekleyenler:** D005–D020 ve D022–D024 öneri durumunda. Toplu değerlendirme tablosu: `docs/decisions/Karar_Oturumu_2026-12-06.md`.
- **Sıradaki:** F0.7.3 kabulü → F0.7.4 (öneri) → F0.8 mimari → F0.9 kapanış. Önerilen dikey dilim planı: `docs/roadmap/Dikey_Dilim_Gunluk_Bulten.md`.

## Açık işler (özet)
- Bağımsız doğruluk, kota ve yeniden yayın hakları (tüm kaynaklar).
- EVDS3 ve SEC Atom uç nokta teyidi; CoinGecko anahtarlı test.
- F0.2 tam kod, commit pin, CVE/SBOM, bağımlılık ve runtime denetimleri.
- F0.3 TEFAS API, EVDS kota, TÜİK otomasyon, KAP üretim ücreti, ticari teklifler.
- F0.4 aday kaynak hak/kota/endeks kapsamı.
- F0.5 yayıncı hakları, GDELT şartları, canlı feed, model ve repo denetimleri.
- F0.6 sözleşme, fiyat teklifleri, LICENSE pin ve FSEK uzman teyidi.
- 35 ürün, 13 TR, 18 global, 20 haber ve 12 lisans test planı çalıştırılmadı.
- Tasarım: PDF sayfa 7 takvim sağ sütun kırpılması (F1 takip maddesi).

## Geçmiş (yeniden eskiye)

### 2026-12-06 — Devir paketi tamamlandı
- Özgün `Ajans_Finans_Lime_Edition_V1.0.pdf` `docs/handover/design/` altına eklendi; 12 sayfa incelendi.
- Palet doğrulandı (#D3F36A, Ink #111111, Mist #F5F6F2); önceki PDF eksikliği ve renk belirsizliği kapandı.
- 15 devir belgesi, 66 kaynak kaydı, eski/yeni test kanıtları, kaynak ZIP yedeği ve başlangıç promptu yerel nihai pakette mevcut.
- Kaynak kodu değişmedi. PDF'deki örnek finansal/lisans verileri gerçek doğrulama değildir.
- GitHub teslim sonucu: `docs/handover/GITHUB_DELIVERY.json`.

### 2026-12-05 — Devir kontrol noktası
- F0.7.2 yerel kabulü kullanıcı tarafından KISMİ olarak onaylandı.
- Kaynak ZIP SHA256 doğrulandı; 66 ID üç matriste eşleşti; 9/9 sentetik test geçti.
- Lime Edition #D3F36A onaylandı; eski teal palet güncel referans değil.
- Kullanıcının açık yayın onayıyla 15 devir belgesi ve test kanıtları depoya eklendi (o tarihte PDF eksik olduğu için devir koşulluydu).

### 2026-12-04 — F0.1 → F0.7.1
- F0.1, F0.2 (statik ön inceleme), F0.3, F0.4, F0.5 ve F0.6 kullanıcı onaylı. F0.6 ile sıfır API maliyetli kişisel MVP kabul edildi (D021).
- F0.7 kısmi teslim; ağ/DNS nedeniyle BLOKE (5 URL denemesi, 0 veri yanıtı).
- F0.7.1: F0.7 kısmi teslim kullanıcı kabulü; bağımsız laboratuvar kaynakları teslim edildi, yerel çalıştırma ve gerçek veri doğrulaması bekleniyordu.
