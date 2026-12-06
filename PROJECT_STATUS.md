## F0.7.3 — V1.1.1 kapanış iyileştirmesi (kısmi), 2026-12-06
- Kullanıcı yerel ortamında 4ac7bd0 için 19/19 Python testi iki kez başarılı (0.030 ve 0.280 sn). Temiz başlangıç sonrası proxy dışı GET / ve takip parametreli GET 200; Chrome parametreli adres açıldı. Önceki 403 nedeni kesinleşmedi.
- V1.1 canlı raporları: TR05 HTTP 200/22 kayıt/9140 ms; G01 DNS/11078 ms; N12 HTTP 200/20 kayıt/63 ms; N13 HTTP 200/15 kayıt/250 ms. Üç temel şema başarısı, bir başarısızlık; bağımsız doğruluk, kota, haklar ve ECB uzun vadeli kararlılığı açık.
- Kullanıcı F5 ve tarayıcı yeniden açılışında dört kaydın korunduğunu bildirdi. JSON/Markdown çıktıları incelendi. 360/768/1440 px ekran görüntülerinde 1/2/3 sütun yerleşimi görüldü; görsel iyileştirme ihtiyacı belirlendi.
- V1.1.1: okunabilir TSİ tarihleri, veri yaşı, kompakt özet ve kaynak metrikleri, bloke kartlar, mobil kontrol alanları, dört HTTP entegrasyon testi eklendi. Rapor şeması 1.1 ve localStorage anahtarı korunuyor. Yeni 23 test ve tarayıcı kabulü henüz çalıştırılmadı.
- Kanıt özeti kullanıcı raporları ve ekran görüntülerinden; özgün yeni dosyalar bu committe arşivlenmedi. Ana dal birleştirilmedi. Nihai kabul bekliyor.

## F0.7.3 V1.1 kapanış adayı — 2026-12-06 (kısmi)
- SEC-001, FUNC-001–004, UX-001–002 ve UI-001–002 kodları ayrı dalda eklendi; BUG-001–004 önceki değişiklikleri korunuyor. Tüm 13 madde için uygulama veya teşhis hazırlığı var; kabul yok.
- Yerel geçmiş: tarayıcı başına son 500 temiz metadata kaydı; retry varsayılan kapalı, izinli geçici hatada 2 sn sonra bir ek deneme. Bu teknik tercihler kullanıcı değerlendirmesine açık.
- GitHub doğrudan DNS erişimi başarısız; kaynaklar bağlayıcı üzerinden güncellendi. Python regresyonu ve tarayıcı testleri çalıştırılmadı. ECB canlı kararlılığı, bağımsız doğruluk, kota ve haklar açık. Ana dal değişmedi.
- Kapanış için yerel test çıktısı, gerçek tarayıcı görevleri ve kullanıcı kabulü gerekli. F0.8 başlamadı.

## F0.7.3 teknik düzeltmeler — 2026-12-06
- BUG-003: DNS/TLS/timeout/connection/HTTP/schema ayrımı ve temiz hata kodları eklendi; sentetik testler yazıldı, henüz çalıştırılmadı.
- BUG-002: ECB için simüle hata senaryoları eklendi; gerçek bağlantı kararlılığı ve geçmiş hatanın nedeni açık.
- BUG-004: referans dönemi, yayın zamanı, sağlayıcı güncelleme zamanı ve alınma zamanı ayrıldı; yaş yalnız zaman damgasına dayanır. Testler yazıldı, henüz çalıştırılmadı.
- BUG-001 dahil dört madde kısmi; diğer dokuz madde bekliyor. Yerel çalışma ortamından GitHub DNS çözümlemesi başarısız; GitHub bağlayıcısı ile ayrı dalda değişiklik yapıldı. Ana dal değişmedi.


## F0.7.3 geliştirme dalı — 2026-12-06 (kısmi)
- Dal: `f0.7.3/bug-001-local-route`; BUG-001 için yerel `/` yoluna takip sorgusu eklenmesini güvenli ayrıştıran değişiklik ve sentetik test eklendi.
- Değişiklik ana dala birleştirilmedi; yerel Python testleri, tarayıcı testleri ve kullanıcı kabulü henüz çalıştırılmadı/alınmadı.
- F0.7.3 kalan 12 madde bekliyor; önceki 9 sentetik testin tarihsel kanıtları korunur.

## Devir paketi tamamlandı — 2026-12-06
- Özgün Ajans_Finans_Lime_Edition_V1.0.pdf docs/handover/design/ altında eklendi; 12 sayfa incelendi.
- Palet doğrulandı: #D3F36A, Ink #111111, Mist #F5F6F2. Önceki PDF eksikliği ve renk belirsizliği kapandı.
- 15 devir belgesi, 66 kaynak kaydı, eski/yeni test kanıtları, kaynak ZIP yedeği ve başlangıç promptu yerel nihai pakette mevcut.
- Kaynak kodu değişmedi. F0.7.2 kısmi kabul; F0.7.3 kapsamı onaylı ancak uygulanmadı. Üretim uygulaması geliştirilmedi.
- PDF'deki örnek finansal/lisans verileri gerçek doğrulama değildir. Takvim sağ sütun kırpılması F1 takip maddesidir.
- Önceki kayıtlar tarihsel durumdur; güncel devir sonucu bu bölümde ve docs/handover/GITHUB_DELIVERY.json içindedir.

## Önceki kayıtlar (tarihsel)

# Proje durumu

## Devir kontrol noktası — 2026-12-05
- F0.7.2 yerel kabulü kullanıcı tarafından KISMİ olarak onaylandı.
- Kanıt: TR05/G01/N12/N13 HTTP 200 ve temel şema başarısı; bağımsız doğruluk, kota ve nihai haklar açık.
- F0.7.3 Data Validation Lab V1.1: 13 maddelik kapsam onaylı, henüz uygulanmadı. Üretim uygulaması yok.
- Kaynak ZIP SHA256 doğrulandı; 66 ID üç matriste eşleşti; 9/9 mevcut sentetik test geçti.
- Lime Edition #D3F36A onaylı. Eski temel tasarım paleti güncel referans değildir; özgün PDF henüz devir paketine alınamadı, ikincil nötr renk farkları açık.
- Devir paketi KOŞULLU; özgün tasarım PDF'i eksik olduğu için nihai kabul tamamlanmadı.
- Kullanıcının açık yayın onayıyla 15 devir belgesi docs/handover/ ve test kanıtları docs/handover/evidence/ altında depoya eklendi. Özgün tasarım PDF’i hâlâ eksik; devir koşullu.

## Önceki kayıt (tarihsel)
# Proje durumu
2026-12-04 — F0.1, F0.2 statik ön inceleme ve F0.3 kullanıcı onaylı. F0.4 kullanıcı onaylı. F0.5 kullanıcı onaylı. F0.6 kullanıcı onaylı; sıfır API maliyetli kişisel MVP kabul edildi. F0.7 kısmi teslim, ağ/DNS nedeniyle BLOKE; 5 URL erişim denemesi, 0 veri yanıtı; yeniden test ve kullanıcı kabulü bekleniyor. F0.6 sözleşme, fiyat teklifleri, LICENSE pin ve FSEK uzman teyidi açık. F0.5 yayıncı hakları, GDELT şartları, canlı feed, model ve repo denetimleri açık. F0.2 tam kod, commit pin, CVE/SBOM, bağımlılık ve runtime denetimleri; F0.3 TEFAS API, EVDS kota, TÜİK otomasyon, KAP üretim ücreti, ticari teklifler; F0.4 aday kaynak hak/kota/endeks kapsamı; F0.6 lisans ve F0.7 canlı erişim testleri açık. 35 ürün, 13 TR ve 18 global ve 20 haber ve 12 lisans test planı çalıştırılmadı. Üretim kodu yok.

- F0.7.1: F0.7 kısmi teslim kullanıcı kabulü; bağımsız laboratuvar kaynakları teslim, yerel çalıştırma ve gerçek veri doğrulaması bekliyor. Önceki açık maddeler korunur.
