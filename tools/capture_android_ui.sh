#!/usr/bin/env bash
set -euo pipefail
PACKAGE="org.rocketspace.spartacus"
OUT_DIR="${1:-artifacts/visual/current}"
mkdir -p "$OUT_DIR"
command -v adb >/dev/null || { echo "adb no está instalado" >&2; exit 1; }
adb get-state >/dev/null
adb shell monkey -p "$PACKAGE" 1 >/dev/null
sleep 4
REMOTE="/sdcard/spartacus-ui-$(date +%Y%m%d-%H%M%S).png"
adb shell screencap -p "$REMOTE"
adb pull "$REMOTE" "$OUT_DIR/apk-screen.png"
adb shell rm -f "$REMOTE"
adb shell getprop ro.build.version.release > "$OUT_DIR/android-version.txt"
adb shell wm size > "$OUT_DIR/display-size.txt"
adb shell wm density > "$OUT_DIR/display-density.txt"
echo "Captura guardada en $OUT_DIR/apk-screen.png"
