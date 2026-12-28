#!/usr/bin/env bash
set -euo pipefail
mkdir -p build/review-screenshots
adb shell wm size 1080x1920
adb shell wm density 420
adb shell settings put system screen_brightness 180
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.thanoon.snake_catcher/.MainActivity
wait_for() {
  for i in $(seq 1 20); do
    # Flutter may have no accessibility root during cold start. Retry safely.
    if adb shell uiautomator dump /sdcard/window.xml >/dev/null 2>&1 && adb pull /sdcard/window.xml /tmp/window.xml >/dev/null 2>&1 && grep -Fq "$1" /tmp/window.xml; then return 0; fi
    sleep 2
  done
  cat /tmp/window.xml 2>/dev/null || true
  adb logcat -d -t 200 | grep -E 'AndroidRuntime|flutter|FATAL EXCEPTION' | tail -40 || true
  return 1
}
tap_text() {
  wait_for "$1"
  coords=$(python3 - "$1" <<'PY'
import re,sys,xml.etree.ElementTree as E
target=sys.argv[1]
for x in E.parse('/tmp/window.xml').iter('node'):
    if x.attrib.get('text') == target or x.attrib.get('content-desc') == target:
        b=list(map(int,re.findall(r'\d+',x.attrib['bounds'])))
        print((b[0]+b[2])//2,(b[1]+b[3])//2)
        break
else:
    raise SystemExit('Button not found: '+target)
PY
)
  adb shell input tap $coords
}
wait_for 'Preview sample motion'
adb exec-out screencap -p > build/review-screenshots/01-camera-off.png
tap_text 'Preview sample motion'
wait_for 'SIMULATED DEMO'
adb exec-out screencap -p > build/review-screenshots/02-simulated-motion.png
tap_text 'Settings'
wait_for 'Telegram alerts'
adb exec-out screencap -p > build/review-screenshots/03-settings.png
