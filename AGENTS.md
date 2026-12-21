# AGENTS.md — Andromeda Automation Guide

This repository is managed by AI agents. All Flutter builds, tests, and Android emulator runs happen on **GitHub Actions** — do not install Android SDKs or emulators locally.

## Repo Facts
- **GitHub:** `eibruhim/Andromeda` (public, default branch `main`)
- **Android package:** `com.example.andromeda` (changeable later)
- **CI runner:** `ubuntu-latest` (with KVM for Android emulator)

## Automated Workflows
1. **Bootstrap (`bootstrap-flutter.yml`)** — Manual (`workflow_dispatch`). Generates the Flutter skeleton (`flutter create`) on GitHub and commits it to `main` if `pubspec.yaml` does not exist yet.
2. **Android Build (`android-build.yml`)** — Automatic on `push`/`pull_request` to `main`, `v*` tags, and manual (`workflow_dispatch`). Runs `flutter analyze`, `flutter test`, builds APK (and AAB on tags or `build_aab=true`), publishes a GitHub Release on `v*` tags, and uploads:
   - `andromeda-build-report` → `build-summary.json`
   - `andromeda-apk-debug` / `andromeda-apk-release` → `*.apk`
   - `andromeda-aab-release` → `*.aab` (when built)
3. **Android Emulator (`android-emulator.yml`)** — Automatic on `push` to `main` touching `lib/**`, `android/**`, `assets/**`, `integration_test/**`, `pubspec.yaml`, or `pubspec.lock`, and manual (`workflow_dispatch`). Runs Pixel 6 headless emulator (API 34 default), executes `integration_test/` if present, launches the app, checks that the process stays alive, and uploads:
   - `andromeda-emulator-artifacts` → `emulator-report.json`, `logcat.txt`, `screenshot.png`, `andromeda-demo.mp4`

## Common Agent Commands (`gh`)
```bash
# List recent workflow runs
gh run list --repo eibruhim/Andromeda --limit 10

# Trigger build (optional release / AAB)
gh workflow run android-build.yml --repo eibruhim/Andromeda -f build_mode=debug -f build_aab=false

# Trigger emulator run
gh workflow run android-emulator.yml --repo eibruhim/Andromeda -f api_level=34 -f record_video=true

# Watch a run until completion
gh run watch <RUN_ID> --repo eibruhim/Andromeda --exit-status

# Download artifacts from a completed run
gh run download <RUN_ID> --repo eibruhim/Andromeda --dir /tmp/andromeda-run

# Create a tagged release (triggers release APK + AAB + GitHub Release)
git tag v0.1.0 && git push origin v0.1.0
```

## Working Rules
- Always inspect `build-summary.json`, `emulator-report.json`, `logcat.txt`, and `screenshot.png` after runs when verifying changes.
- Keep `integration_test/` tests deterministic and fast so emulator CI finishes well inside the 30-minute timeout.
- Never commit secrets, `.env` files, or Android keystores (`*.jks`, `*.keystore`, `key.properties`).
- Remember: commits pushed by `GITHUB_TOKEN` inside GitHub Actions do **not** trigger other `push` workflows; trigger downstream checks explicitly via `gh workflow run` when needed.
