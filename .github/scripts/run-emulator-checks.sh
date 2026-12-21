#!/usr/bin/env bash
set -euo pipefail

mkdir -p emulator-artifacts

APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
adb logcat -c || true
adb install -r "$APK_PATH"

# Detect package name dynamically from Gradle config
PKG="$(awk -F'"' '/applicationId[[:space:]]*=/{print $2; exit}' android/app/build.gradle android/app/build.gradle.kts 2>/dev/null || true)"
if [ -z "$PKG" ]; then
  PKG="$(awk '/applicationId[[:space:]]+/{gsub(/["'"'"']/, "", $2); print $2; exit}' android/app/build.gradle 2>/dev/null || true)"
fi
if [ -z "$PKG" ]; then
  PKG="com.example.andromeda"
fi
echo "Detected package: $PKG"

INTEGRATION_STATUS="skipped"
if [ "${RUN_INTEGRATION_TESTS:-true}" = "true" ] && [ -d integration_test ]; then
  echo "Running integration tests..."
  if flutter test integration_test; then
    INTEGRATION_STATUS="passed"
  else
    INTEGRATION_STATUS="failed"
  fi
fi

echo "Launching $PKG..."
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1
sleep 8

echo "Capturing screenshot..."
adb exec-out screencap -p > emulator-artifacts/screenshot.png

VIDEO_CAPTURED="false"
if [ "${RECORD_VIDEO:-true}" = "true" ]; then
  echo "Recording 15s video..."
  if adb shell screenrecord --time-limit 15 /sdcard/andromeda-demo.mp4; then
    if adb pull /sdcard/andromeda-demo.mp4 emulator-artifacts/andromeda-demo.mp4; then
      VIDEO_CAPTURED="true"
    fi
  fi
fi

echo "Capturing logcat diagnostics..."
adb logcat -d -t 500 > emulator-artifacts/logcat.txt || true

APP_PID="$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r' || true)"
FATAL_COUNT="$(grep -cE 'FATAL EXCEPTION|E/AndroidRuntime|E/flutter' emulator-artifacts/logcat.txt || true)"

PKG="$PKG" \
INTEGRATION_STATUS="$INTEGRATION_STATUS" \
APP_PID="$APP_PID" \
FATAL_COUNT="$FATAL_COUNT" \
VIDEO_CAPTURED="$VIDEO_CAPTURED" \
python3 - <<'PY'
import json, os, datetime

screenshot = "emulator-artifacts/screenshot.png"
video = "emulator-artifacts/andromeda-demo.mp4"
logcat = "emulator-artifacts/logcat.txt"

report = {
    "workflow": "android-emulator",
    "package": os.environ.get("PKG", ""),
    "api_level": os.environ.get("API_LEVEL"),
    "sha": os.environ.get("GITHUB_SHA"),
    "run_id": os.environ.get("GITHUB_RUN_ID"),
    "integration_tests": os.environ.get("INTEGRATION_STATUS", "skipped"),
    "app_running": bool(os.environ.get("APP_PID", "")),
    "fatal_or_flutter_error_lines": int(os.environ.get("FATAL_COUNT", "0") or 0),
    "screenshot_bytes": os.path.getsize(screenshot) if os.path.exists(screenshot) else 0,
    "video_captured": os.environ.get("VIDEO_CAPTURED") == "true" and os.path.exists(video),
    "logcat_bytes": os.path.getsize(logcat) if os.path.exists(logcat) else 0,
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
}
with open("emulator-artifacts/emulator-report.json", "w") as f:
    json.dump(report, f, indent=2)

lines = [
    "## Android Emulator Report",
    f"- **Package:** `{report['package']}` (API {report['api_level']})",
    f"- **App running:** `{report['app_running']}`",
    f"- **Integration tests:** `{report['integration_tests']}`",
    f"- **Fatal/Flutter error lines:** `{report['fatal_or_flutter_error_lines']}`",
    f"- **Screenshot bytes:** `{report['screenshot_bytes']}`",
    f"- **Video captured:** `{report['video_captured']}`",
]
with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as sf:
    sf.write("\n".join(lines) + "\n")
print(json.dumps(report, indent=2))
PY

if [ "$INTEGRATION_STATUS" = "failed" ]; then
  echo "::error::Integration tests failed."
  exit 1
fi
if [ -z "$APP_PID" ]; then
  echo "::error::App process ($PKG) is not running after launch! Check logcat.txt."
  exit 1
fi
