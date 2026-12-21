# Andromeda

Flutter projesi için GitHub Actions tabanlı bulut build ve emülatör test deposu. Düşük özellikli bilgisayarlarda yerel Android SDK / emülatör kurmaya gerek kalmadan tüm derleme ve emülatör testleri GitHub üzerinde çalışır.

- **Paket adı (org):** `com.example` (`com.example.andromeda` — daha sonra değiştirilebilir)
- **Görünürlük:** `public` (standart GitHub Actions runner'ları ücretsiz ve sınırsız)

## GitHub Actions İş Akışları

### 1. Android Build (`android-build.yml`)
- `main` dalına her `push` / `pull_request` işleminde ve manuel olarak (**Actions → Android Build (APK / AAB) → Run workflow**) çalışır.
- `flutter analyze`, `flutter test` ve `flutter build apk` adımlarını çalıştırır.
- Çıktıları **Artifacts** sekmesinden indirebilirsiniz (`andromeda-apk-debug` veya `andromeda-apk-release`).
- İsteğe bağlı olarak manuel çalıştırmada `build_aab: true` seçerek Google Play için `.aab` paketi üretebilirsiniz.

### 2. Android Emulator Test (`android-emulator.yml`)
- **Actions → Android Emulator Test → Run workflow** ile manuel başlatılır.
- `ubuntu-latest` üzerinde KVM donanım hızlandırmalı headless Android emülatörü (Pixel 6, varsayılan API 34) başlatır.
- Varsa `integration_test/` testlerini çalıştırır.
- Uygulamayı başlatıp **ekran görüntüsü** (`screenshot.png`) ve isteğe bağlı **15 saniyelik ekran kaydı** (`andromeda-demo.mp4`) alır; **Artifacts** sekmesinden indirilebilir.

> **Not:** `pubspec.yaml` ve `android/` klasörü henüz depoda yoksa her iki iş akışı da hata vermeden atlanır ve bilgi notu bırakır.

## Flutter Projesini Başlatma

Flutter SDK kurulu bir ortamda (veya ileride eklenecek bulut kurulumda):

```bash
flutter create . --org com.example --project-name andromeda
flutter pub get
```
