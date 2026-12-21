# Andromeda

Flutter projesi için **tam otomatik** GitHub Actions tabanlı bulut build ve emülatör test deposu. Düşük özellikli PC'lerde yerel Android SDK / emülatör kurmaya gerek kalmadan yapay zeka ajanları ve geliştiriciler tüm süreci GitHub üzerinden yönetir.

- **Paket adı (org):** `com.example` (`com.example.andromeda` — daha sonra değiştirilebilir)
- **Görünürlük:** `public` (standart GitHub Actions runner'ları ücretsiz ve sınırsız)
- **Ajan kılavuzu:** [AGENTS.md](AGENTS.md)

## Otomatik İş Akışları

| İş Akışı | Tetiklenme | Çıktılar (Artifacts / Release) |
| --- | --- | --- |
| [bootstrap-flutter.yml](.github/workflows/bootstrap-flutter.yml) | Manuel (`workflow_dispatch`) | Flutter proje iskeletini (`flutter create`) GitHub üzerinde oluşturup `main` dalına commitler |
| [android-build.yml](.github/workflows/android-build.yml) | `main` push/PR, `v*` tag, manuel | `andromeda-build-report` (`build-summary.json`), APK (`debug`/`release`), isteğe bağlı AAB; `v*` tag'de otomatik **GitHub Release** |
| [android-emulator.yml](.github/workflows/android-emulator.yml) | `lib/`, `android/`, `assets/`, `integration_test/`, `pubspec.*` değişimlerinde otomatik ve manuel | `andromeda-emulator-artifacts` (`emulator-report.json`, `logcat.txt`, `screenshot.png`, `andromeda-demo.mp4`) |
