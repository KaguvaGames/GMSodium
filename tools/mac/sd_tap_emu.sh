#!/bin/bash
# Opens the demo APK (Default config) on the Mac mini's emulator and presses through one page: menu -> password page ->
# text field (on-screen keyboard) -> type -> back with the button, then with Android's Back key. Screenshots in ~/emu/gmsodium_tap/.
# Usage (on the Mac): bash sd_tap_emu.sh <apk>. Takes the same lock as ~/tools/emu_run.sh.
export JAVA_HOME=~/tools/jdk17/Contents/Home ANDROID_HOME=~/Library/Android/sdk
A="$ANDROID_HOME/platform-tools/adb -s emulator-5554"; P=com.kaguva.gmsodium; O=~/emu/gmsodium_tap; L=~/emu/.lock
for i in $(seq 1 240); do
    mkdir $L 2>/dev/null && { echo $$ > $L/pid; break; }
    H=$(cat $L/pid 2>/dev/null); [ -n "$H" ] && ! kill -0 $H 2>/dev/null && rm -rf $L
    sleep 5
done
[ "$(cat $L/pid 2>/dev/null)" = $$ ] || { echo "emulator busy"; exit 9; }
trap 'rm -rf $L' EXIT
bash ~/tools/emu_start.sh </dev/null >/dev/null 2>&1
rm -rf $O; mkdir -p $O
ACT=$($ANDROID_HOME/build-tools/35.0.0/aapt2 dump badging "$1" 2>/dev/null | sed -n "s/^launchable-activity: name='\([^']*\)'.*/\1/p" | head -1)
$A uninstall $P >/dev/null 2>&1; $A install -r -g "$1" 2>&1 | tail -1
$A logcat -c; $A shell am start -W -n "$P/$ACT" 2>&1 | grep Status
tap() { $A shell input swipe $1 $2 $1 $2 180 </dev/null; sleep 2; }        # GameMaker misses shorter taps
shot() { $A exec-out screencap -p > $O/$1.png </dev/null; }
keyboard() { echo "$1: $($A shell dumpsys input_method </dev/null | grep -o 'mInputShown=[a-z]*' | head -1)"; }
sleep 12; shot 1_menu
tap 810 510; shot 2_page; keyboard "page"
tap 400 161; sleep 1; keyboard "field tapped"; $A shell input text "abc" </dev/null; sleep 2; shot 3_typed
tap 2200 330; keyboard "tapped outside"; shot 4_outside
tap 2210 48; shot 5_button_back
tap 810 510; shot 6_page; $A shell input keyevent 4 </dev/null; sleep 2; shot 7_key_back
$A logcat -d | grep -E 'FATAL|UnsatisfiedLink|GMSD|yoyo.*ERROR' | head
$A shell am force-stop $P; $A uninstall $P >/dev/null
