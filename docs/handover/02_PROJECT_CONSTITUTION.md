# Proje anayasası

5 Aralık 2026 · Kaynak kontrol noktası: `23f9d685f7abefe3dea287116d4bdd358fcc57b4`

# Proje anayasası
## Amaç
Türkiye ve dünya piyasalarını tek merkezde izlemek; haberleri kaynaklarıyla ilişkilendirmek; günlük araştırma arşivi oluşturmak.
## İlkeler
- İşlevsellik ve UI/UX eş öncelikli; mevcut çalışan özellikler regresyona karşı korunur.
- Kaynak, veri zamanı, gecikme ve güncellik her fiyatla birlikte gösterilir.
- Eksik veri sıfır olarak gösterilmez. Gerçekleşen olay, yorum ve beklenti ayrılır.
- Kullanıcı verileri yerel öncelikli; API anahtarları sunucuda saklanır.
- Otomatik emir, kişiselleştirilmiş al/sat tavsiyesi, lisanssız veri dağıtımı kapsam dışıdır.
- Her aşama ayrı sürüm, değişiklik günlüğü, test kanıtı ve kullanıcı onayı ile kapanır.
## Başarı ölçütleri
Bülten yeniden üretilebilir; kaynaklara erişilebilir; 360–1440 px genişlikte ana görevler tamamlanabilir; yedek geri yüklenebilir.


## Devir kuralları
Kaynak ZIP değişmez. Gerçek ve sentetik testler ayrılır. Öneri kararlar kullanıcı onayı olmadan kesinleşmez. Sırlar yayımlanmaz. Üretim koduna F0 kapanmadan başlanmaz. Yeni sohbette F0.7.3 kapsamı esas alınır; devirde kod geliştirilmez.
