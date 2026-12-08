# CI ve sürüm çıkarma

Durum: CI kuruldu (2026-12-06). Düzen Minik Sofra ile aynı. `android/` klasörü ilk main derlemesinde Flutter şablonundan üretilip repoya işlenir.

## Derleme ortamı

- Claude'un bulut ortamında genellikle Flutter yoktur. Analiz, test ve APK derlemesi GitHub Actions'ta yapılır (`.github/workflows/ci.yml`).
- Yerel geliştirme (Flutter kuruluysa): `flutter pub get && flutter analyze && flutter test && flutter run`.

## CI çıktılarını okuma

Bulut ortamından iş akışı günlüklerine ve artifact indirmelerine erişilemez. Bu yüzden CI
çıktıları her çalıştırmada **`ci-logs` dalına** yazılır:

- `SUMMARY.txt`: analiz / test / derleme sonucu
- `02-analyze.txt`, `03-test.txt`, derleme günlükleri
- `screens/*.png`: uygulamanın ekran görüntüleri
- `ajans-finans-arm64.apk`: son derlenen APK

```
git fetch -f origin ci-logs:refs/remotes/origin/ci-logs
git show origin/ci-logs:SUMMARY.txt
```

## Sürüm çıkarma

Etiket göndermek bu ortamda engelli. Bunun yerine:

1. `pubspec.yaml` içindeki sürümü artır; `lib/core/surum.dart` içindeki sürümü de aynı yap (Daha sekmesinde görünür, bir test ikisini karşılaştırır).
2. `CHANGELOG.md` dosyasını o sürüm için yaz.
3. Commit mesajına **`[release]`** ekleyip main'e gönder.
4. CI, `v<sürüm>` etiketiyle GitHub Release oluşturur ve APK'yı ekler.

## İmza

- `android/app/build.gradle.kts`, `android/key.properties` varsa yayın anahtarıyla, yoksa
  hata ayıklama anahtarıyla imzalar. CI bu dosyayı repo sırlarından yazar:
  `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
- Sırlar GitHub'da: Settings → Secrets and variables → Actions → New repository secret.
- APK'nın hangi anahtarla imzalandığı `ci-logs` dalında `09-signer.txt` dosyasında görünür.
  Güncellemelerin eski sürümün üstüne kurulabilmesi için bu parmak izi hep aynı kalmalı.
- Anahtar dosyası proje sahibinde kalır, **asla repoya eklenmez**. Kaybolursa yeni sürümler
  eskisinin üstüne kurulamaz (sil-kur gerekir, telefondaki veri gider).

## Telefona kurulum

Sade adımlar: `docs/telefona-kurulum.md`.
