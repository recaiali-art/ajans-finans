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

1. `pubspec.yaml` içindeki sürümü artır.
2. `CHANGELOG.md` dosyasını o sürüm için yaz.
3. Commit mesajına **`[release]`** ekleyip main'e gönder.
4. CI, `v<sürüm>` etiketiyle GitHub Release oluşturur ve APK'yı ekler.

## İmza

- İlk sürümlerde hata ayıklama (debug) APK yeterli.
- Yayın anahtarı oluşturulursa repo sırlarına eklenir (`ANDROID_KEYSTORE_BASE64` vb.). Anahtar dosyası proje sahibinde kalır, **asla repoya eklenmez**.
