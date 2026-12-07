# Ajans Finans – ajan talimatları

Bu dosya Claude Code ve diğer kodlama ajanlarının ortak ana talimatıdır.
`CLAUDE.md` bu dosyayı içeri aktarır; ortak kuralları yalnızca burada değiştir.

## Proje

Kişisel finans gündemi takip uygulaması. Flutter, yalnızca Android, tek kullanıcı,
veriler cihazda. Arayüz ve bütün metinler **Türkçe**. Proje sahibiyle Türkçe konuş;
kod içi yorumlar da Türkçe olsun. Proje sahibi bir öğretmendir, yazılımcı değildir.
Açıklamaları sade ve kısa tut, seçimleri seçenekli kartlarla sun.

Güncel sürüm: 0.0.2 (deneme; ilk tam sürüm 0.1.0 olacak).

## Bağlam dosyaları

Ayrıntılar `docs/` altındadır. Hangi dosyanın ne zaman okunacağı `docs/README.md`
dosyasında yazar. Göreve başlamadan önce bu haritaya bak ve yalnızca görevle ilgili
dosyaları oku.

## Komutlar

```
flutter pub get
flutter analyze        # uyarısız geçmeli
flutter test
flutter run
```

Bulut ortamında genellikle Flutter yoktur. O durumda analiz, test ve derleme sonucunu
CI'dan oku (bkz. `docs/ci-ve-surum.md`).

## Mimari (iskelet kurulunca kesinleşir)

```
lib/
  core/        tarih, sayı ve para biçimi (Türkçe), saat dilimi (Europe/Istanbul)
  domain/      modeller ve saf iş kuralları (kur, duyuru, takip kalemi, bülten); Flutter import etmez
  sources/     kaynak okuyucular: indir → ayrıştır → modele çevir (TCMB XML, RSS)
  data/        yerel depo (tek JSON belgesi) ve yedek
  state/       ChangeNotifier denetleyici; bütün yazmalar tek yerden
  ui/          tema, ortak bileşenler, ekranlar
```

## Değişmez kurallar

- **Kaynak ve zaman:** Ekranda gösterilen her sayının ve haberin yanında kaynağı ve veri zamanı yazar ("TCMB · 06.12 15:30"). Zamanı bilinmeyen veri "zaman bilinmiyor" diye gösterilir.
- **Eksik veri sıfır değildir:** Veri gelmezse "—" ve kısa bir açıklama gösterilir. Eski veri, yeni veri gibi gösterilmez; son başarılı veri tarihiyle durur.
- **Dönem ≠ yayın zamanı:** Bir verinin ait olduğu dönem (ör. "2025 enflasyonu") ile yayınlandığı zaman ayrı tutulur.
- **Yalnız ücretsiz ve herkese açık kaynaklar:** Kaynak listesi `docs/kararlar.md` dosyasındadır. Ücretli API, kazıma (scraping) veya oturum açma gerektiren kaynak, proje sahibinin onayı olmadan eklenmez.
- **Haber metni kopyalanmaz:** Duyurularda yalnız başlık, tarih ve bağlantı saklanır.
- **Tavsiye yok:** Uygulama al/sat önerisi vermez, emir iletmez.
- **Veri cihazda kalır:** Takip listesi, notlar ve bülten arşivi yerel olarak saklanır. Yedek dosyası aynı biçimdedir. Eski yedeklerin yüklenebilmesi korunur.
- **Tasarım:** Görünüşle ilgili değişiklik önce tuvalde yapılır, sonra koda aktarılır (`docs/tasarim.md`). Renk ve ölçü değerleri ekranlara gömülmez; temadan alınır.
- **Logo ve ikon:** Proje sahibi onay vermeden logo, uygulama ikonu veya açılış görseli değiştirilmez.
- **Gizli bilgi:** Keystore, parola ve API anahtarı asla repoya eklenmez. Repo herkese açıktır.

## Çalışma akışı

1. Her yol haritası maddesi ayrı bir PR'dır. PR açıklaması Türkçe ve kısa olur.
2. Ekran işlerinde önce tuval: proje sahibi onaylamadan ekran kodlanmaz.
3. Yeni iş kuralı önce `domain/` içinde testle yazılır, sonra ekrana bağlanır.
4. Kullanıcıya görünen her değişiklik `CHANGELOG.md` dosyasına girer.
5. Oturum sonunda `/proje-hafizasi` becerisiyle hafıza güncellenir.

## Testler

- `test/` altında iş kuralları ve kaynak ayrıştırıcıları için birim testleri, ekran akışları için widget testleri bulunur.
- Kaynak testleri ağa çıkmaz; `test/fixtures/` içindeki örnek dosyalarla çalışır.
- Ekran eklediğinde ekran görüntüsü testine bir adım ekle.
- "RenderFlex overflowed" bir test hatasıdır. Uzun metinleri `Expanded` ya da `Flexible` ile sar.
