---
name: proje-hafizasi
description: Ajans Finans'ta bir oturumu kapatmadan önce proje hafızasını günceller - yeni kararları, yol haritası durumunu ve bağlam haritasını işler, eskimiş bilgiyi temizler. Proje sahibi "hafızayı güncelle", "kaydet", "oturumu kapat" dediğinde ya da anlamlı bir iş bittiğinde kullan.
---

# Proje hafızasını güncelle

Amaç: Bu oturumda öğrenilen kalıcı bilgiyi doğru dosyaya yazmak; geçici bilgiyi
dışarıda bırakmak. Yazmadan önce ilgili dosyayı oku, tekrar eden satır ekleme.

## 1. Oturumu gözden geçir

Bu oturumda şunlardan biri oldu mu?

- Proje sahibinin verdiği ya da onayladığı bir **karar** (bir yolun seçilmesi veya reddedilmesi)
- Yol haritasında bir maddenin **tamamlanması**, başlaması ya da değişmesi
- Kalıcı bir **kural** (her zaman yap / asla yapma)
- Bir **tasarım** değişikliği (renk, bileşen, logo)
- CI, derleme veya sürüm sürecinde bir değişiklik

Hiçbiri olmadıysa güncelleme yapma, bunu söyle ve bitir.

## 2. Doğru dosyaya yaz

| Bilgi | Dosya |
|---|---|
| Linkler, "şu an neredeyiz" | `PROJE_KAYDI.md` (kısa tut; ayrıntı docs'ta) |
| Karar ve gerekçesi | `docs/kararlar.md` (en üste, sürüm başlığı altına) |
| Yol haritası durumu | `docs/yol-haritasi.md` |
| Her görevde geçerli kural | `AGENTS.md` → "Değişmez kurallar" (kısa tut) |
| Tasarım | `docs/tasarim.md` |
| CI / sürüm | `docs/ci-ve-surum.md` |

Yazma kuralları:

- Yalnızca proje sahibinin söylediği ya da onayladığı şeyi karar olarak yaz. Kendi önerini karar gibi yazma.
- Koddan okunabilecek bilgiyi (dosya listesi, fonksiyon imzası) kopyalama.
- Geçici durumu ("şu an şu hatayı ayıklıyoruz") yazma.
- Ortak kuralları `CLAUDE.md`'ye değil `AGENTS.md`'ye yaz; `CLAUDE.md` yalnızca Claude'a özel notlar içindir.

## 3. Eskimiş bilgiyi temizle

- Yeni bilgi eski bir satırla çelişiyorsa eski satırı güncelle; ikisini yan yana bırakma.
- "Bekleyen kararlar" altındaki bir madde karara bağlandıysa onu "Verilmiş kararlar"a taşı.
- Bir dosya uzadıysa (yaklaşık 150 satırı geçtiyse) tekrar eden maddeleri birleştir.

## 4. Haritayı denetle

`docs/` altına dosya eklendiyse, silindiyse ya da adı değiştiyse `docs/README.md`
tablosunu güncelle. `docs/` içindeki her dosya tabloda olmalı; tabloda olup klasörde
olmayan dosya kalmamalı.

## 5. Rapor ver

Proje sahibine kısa bir liste ver: hangi dosyada ne değişti. Karar olarak yazmaktan
emin olmadığın bir şey varsa yazmadan önce sor.
