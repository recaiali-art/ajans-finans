## V1.1.1 — F0.7.3 kapanış iyileştirmesi, 2026-12-06
- Türkçe TSİ zaman gösterimi, okunabilir yaş, kompakt Lime Edition metrikleri, içerik yüksekliğine göre kartlar, kompakt bloke kaynaklar, mobil kontrol alanları.
- Dört gerçek loopback HTTP entegrasyon testi eklendi (toplam 23); V1.1.1 testleri henüz çalıştırılmadı. V1.1 için kullanıcı 19/19 başarı, 200/200 yerel GET, dört canlı deneme ve kalıcı geçmiş doğrulaması bildirdi.
- Rapor şeması ve geçmiş anahtarı değişmedi; G01 DNS ve ECB kararlılığı açık. Kullanıcı kabulü bekliyor.

## F0.7.3 V1.1 kapanış adayı (kısmi) — 2026-12-06
- İzin kapısı sıkılaştırıldı, kontrollü retry ve regresyon senaryoları eklendi.
- Lime Edition responsive kartlar, pasif bloke kaynaklar, temiz yerel geçmiş, kaynak istatistikleri ve V1.1 raporları eklendi.
- Testler henüz çalıştırılmadı; gerçek ECB kararlılığı açık. Önceki kanıtlar korunur.

## F0.7.3 — ağ teşhisi ve tarih ayrımı (kısmi)
- DNS, TLS, timeout, connection, HTTP ve schema hata sınıfları; ECB simüle hatalar; referans/yayın/güncelleme/alınma tarihleri ayrımı.
- Yeni testler yazıldı; çalıştırılmadı. Canlı ECB testi yapılmadı. Önceki test kanıtları korunur.


## F0.7.3 BUG-001 — 2026-12-06 (geliştirme, kısmi)
- Ayrı dalda GET `/` için takip sorgu parametreleri güvenli yol çözümlemesiyle kabul ediliyor; Host denetimi ve POST `/test` token/Origin kapısı korunuyor.
- Birim test senaryosu eklendi; testler henüz çalıştırılmadı. Ana dala birleştirilmedi.

## Devir paketi tamamlandı — 2026-12-06
- Özgün Ajans_Finans_Lime_Edition_V1.0.pdf docs/handover/design/ altında eklendi; 12 sayfa incelendi.
- Palet doğrulandı: #D3F36A, Ink #111111, Mist #F5F6F2. Önceki PDF eksikliği ve renk belirsizliği kapandı.
- 15 devir belgesi, 66 kaynak kaydı, eski/yeni test kanıtları, kaynak ZIP yedeği ve başlangıç promptu yerel nihai pakette mevcut.
- Kaynak kodu değişmedi. F0.7.2 kısmi kabul; F0.7.3 kapsamı onaylı ancak uygulanmadı. Üretim uygulaması geliştirilmedi.
- PDF'deki örnek finansal/lisans verileri gerçek doğrulama değildir. Takvim sağ sütun kırpılması F1 takip maddesidir.
- Önceki kayıtlar tarihsel durumdur; güncel devir sonucu bu bölümde ve docs/handover/GITHUB_DELIVERY.json içindedir.

## Önceki kayıtlar (tarihsel)

# Değişiklik günlüğü

## Devir kontrol noktası — 2026-12-05
- F0.7.2 yerel kabulü kullanıcı tarafından KISMİ olarak onaylandı.
- Kanıt: TR05/G01/N12/N13 HTTP 200 ve temel şema başarısı; bağımsız doğruluk, kota ve nihai haklar açık.
- F0.7.3 Data Validation Lab V1.1: 13 maddelik kapsam onaylı, henüz uygulanmadı. Üretim uygulaması yok.
- Kaynak ZIP SHA256 doğrulandı; 66 ID üç matriste eşleşti; 9/9 mevcut sentetik test geçti.
- Lime Edition #D3F36A onaylı. Eski temel tasarım paleti güncel referans değildir; özgün PDF henüz devir paketine alınamadı, ikincil nötr renk farkları açık.
- Devir paketi KOŞULLU; özgün tasarım PDF'i eksik olduğu için nihai kabul tamamlanmadı.
- Kullanıcının açık yayın onayıyla 15 devir belgesi docs/handover/ ve test kanıtları docs/handover/evidence/ altında depoya eklendi. Özgün tasarım PDF’i hâlâ eksik; devir koşullu.

## Önceki kayıtlar
# Değişiklik günlüğü
## F0.7 — 2026-12-04
- F0.6 onaylı; 0 API maliyetli kişisel MVP.
- 5 URL erişim denemesi, 4 doğrudan curl DNS hatası; 0 veri yanıtı. 66 kayıtlı matris, kanıt, rapor ve yerel güvenli test kılavuzu. F0.7 bloke.

## F0.6 — 2026-12-04
- 66 kaynak kaydı birleştirildi; hak matrisi, maliyet ve teknik lisans ön denetimi.
- 12 yeni test planı; F0.5 kullanıcı onaylı, açık maddeler korundu.

## F0.5 — 2026-12-04
- Haber kaynak kataloğu, teknik rapor ve entegrasyon planı; 20 test senaryosu.
- F0.4 kullanıcı onaylı; önceki açık denetimler korunuyor.

## F0.4 — 2026-12-04
- Küresel veri kataloğu ve teknik rapor; kota modeli ve 18 test planı.
- FRED arşiv/AI ve Twelve Data display kısıtları kaydedildi.
- F0.3 kullanıcı onaylı; açık denetimler korunuyor.

## F0.3 — 2026-12-04
- Türkiye veri kataloğu ve teknik fizibilite raporu.
- EVDS3, MKK/KAP, BIST lisansları, takvim ve fon erişimi araştırıldı.
- F0.2 statik inceleme kullanıcı onaylı; açık denetimler korunuyor.

## F0.2 — 2026-12-04
- Repo ön inceleme, karşılaştırma, lisans, yeniden kullanım ve doğrulama belgeleri.
- OpenBB geçişi, borsapy veri hakları ve FinBERT model lisansı riskleri kaydedildi.
- Üretim kodu yok.
## V1.0 — 2026-12-04
- Ajans Finans başlangıç şartnamesi ve depo yönetim belgeleri.
- Üretim kodu yok.

- F0.7.1: F0.7 kısmi teslim kullanıcı kabulü; bağımsız laboratuvar kaynakları teslim, yerel çalıştırma ve gerçek veri doğrulaması bekliyor. Önceki açık maddeler korunur.
