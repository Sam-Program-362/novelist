#!/usr/bin/env bash
# Installs the release APK on the CI emulator, launches it, and reports whether
# the process survives. Crash traces are surfaced as GitHub annotations.
set -u
PKG=it.returntrue.novelist
APK=build/app/outputs/flutter-apk/app-x86_64-release.apk
mkdir -p diag

enc() { local s="$1"; s="${s//'%'/'%25'}"; s="${s//$'\r'/}"; s="${s//$'\n'/'%0A'}"; printf '%s' "$s"; }

adb wait-for-device
echo "ABIs: $(adb shell getprop ro.product.cpu.abilist)"
adb install -r "$APK" 2>&1 | tee diag/install.txt
adb logcat -c
adb shell am start -W -n "$PKG/.MainActivity" 2>&1 | tee diag/start.txt
sleep 25
pid=$(adb shell pidof "$PKG" | tr -d '\r')
adb logcat -d -v threadtime > diag/logcat.txt
adb shell dumpsys activity activities | grep -E "mResumedActivity|topResumedActivity" | head -3 > diag/top.txt || true

if [ -n "$pid" ]; then
  echo "::notice title=Launch test::App process alive after 25s (pid $pid). $(enc "$(grep -m1 "Displayed $PKG" diag/logcat.txt | sed -E "s/^.{0,33}//")") Top: $(enc "$(cat diag/top.txt)")"
else
  echo "::error title=Launch test::App process is NOT running 25s after launch (crashed / exited)."
fi

# Java/Kotlin crash
java=$(grep -n "FATAL EXCEPTION" diag/logcat.txt | head -1 | cut -d: -f1)
if [ -n "$java" ]; then
  echo "::error title=Java crash (AndroidRuntime)::$(enc "$(sed -n "${java},$((java + 60))p" diag/logcat.txt | sed -E 's/^.{0,33}//' | cut -c1-260)")"
fi
# Native crash (tombstone)
native=$(grep -n -E "F DEBUG|F libc|Abort message" diag/logcat.txt | head -1 | cut -d: -f1)
if [ -n "$native" ]; then
  sig=$(grep -m1 -E "Fatal signal" diag/logcat.txt | sed -E 's/^.{0,33}//')
  tomb=$(grep -E " F DEBUG " diag/logcat.txt | grep -vE "^\s*$" | sed -E 's/^.{0,33}//' | grep -E "signal|Abort|Cause|backtrace|#[0-9]{2} " | head -40 | cut -c1-260)
  echo "::error title=Native crash::$(enc "${sig}"$'\n'"${tomb}")"
fi
# Flutter / Dart errors
fl=$(grep -E " [EF] flutter|E/flutter|Dart Error|Unhandled Exception" diag/logcat.txt | head -40 | sed -E 's/^.{0,33}//' | cut -c1-260)
[ -n "$fl" ] && echo "::warning title=Flutter log errors::$(enc "$fl")"
# Anything from our process at error level, as a fallback
if [ -z "$java$native$fl" ]; then
  other=$(grep -E " E | F " diag/logcat.txt | grep -iE "$PKG|flutter|ActivityManager|AndroidRuntime|PackageManager|linker" | head -50 | sed -E 's/^.{0,33}//' | cut -c1-260)
  [ -n "$other" ] && echo "::warning title=Error-level log lines::$(enc "$other")"
fi
[ -n "$pid" ] || exit 1
exit 0
