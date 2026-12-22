#!/bin/bash
# Runs the autotest APK (tools/windows/sd_apk.ps1 -Autotest) on a real Android phone over adb from this laptop, until its
# result line, and leaves its log and logcat in <out> (default D:/gmsodium_build/pixel). Installs, runs, then uninstalls.
# Usage: bash tools/windows/sd_run_pixel.sh <apk> <adb serial> [seconds] [out]
ADB=/d/Android/sdk/platform-tools/adb.exe; P=com.kaguva.gmsodium; O=${4:-/d/gmsodium_build/pixel}
A="$ADB -s $2"
AAPT=$(ls -d /d/Android/sdk/build-tools/*/ | sort -V | tail -1)aapt2.exe
rm -rf "$O"; mkdir -p "$O"
ACT=$("$AAPT" dump badging "$1" 2>/dev/null | sed -n "s/^launchable-activity: name='\([^']*\)'.*/\1/p" | head -1)
$A uninstall $P >/dev/null 2>&1; $A install -r "$1" 2>&1 | tail -1
$A logcat -c; $A shell am start -W -n "$P/$ACT" 2>&1 | grep -E 'Status|TotalTime|Error'
E=$(( $(date +%s) + ${3:-240} )); R="time limit"
while [ $(date +%s) -lt $E ]; do sleep 3
    $A logcat -d 2>/dev/null | grep -q 'GMSD: done RESULT=' && { R="result line"; sleep 2; break; }
    $A shell pidof $P >/dev/null || { R="app gone"; break; }
done
echo "end: $R"
$A logcat -d > "$O/logcat.txt"
$A shell run-as $P ls files | tr -d '\r' | grep autotest | while read -r f; do $A exec-out run-as $P cat files/$f > "$O/$f" </dev/null; done
grep -E 'FATAL|signal [0-9]+ \(SIG|UnsatisfiedLink|dlopen failed' "$O/logcat.txt" | head -8
$A shell am force-stop $P; $A uninstall $P >/dev/null
grep -v '^PASS' "$O/gmsodium_autotest_log.txt"
