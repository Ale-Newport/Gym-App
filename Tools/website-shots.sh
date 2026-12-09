#!/usr/bin/env bash
# Captures the website's programme shot (EN and ES) on a temporary simulator and writes
# site/assets/shots/<lang>/iphone-09-program.webp (+ a 360 px variant). Needs ImageMagick and cwebp.
#   Tools/website-shots.sh
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

Tools/with-temp-sim.sh "iPhone 18 Pro Max" --boot -- bash -c '
  # A 12-hour region so the clock reads 9:41 like the App Store set, then the same status bar.
  xcrun simctl spawn "$SIM_UDID" defaults write -g AppleLocale -string en_US
  xcrun simctl shutdown "$SIM_UDID"; xcrun simctl boot "$SIM_UDID"; xcrun simctl bootstatus "$SIM_UDID" -b >/dev/null
  xcrun simctl status_bar "$SIM_UDID" override --time "9:41" --dataNetwork wifi --wifiMode active \
    --wifiBars 3 --cellularMode active --cellularBars 4 --operatorName "" \
    --batteryState discharging --batteryLevel 100
  xcodebuild test -project GymApp.xcodeproj -scheme GymApp -destination "id=$SIM_UDID" \
    -only-testing:GymAppUITests/AppStoreScreenshotTests/testCaptureWebsiteProgramEnglish \
    -only-testing:GymAppUITests/AppStoreScreenshotTests/testCaptureWebsiteProgramSpanish \
    -resultBundlePath "'"$work"'/shots.xcresult" -quiet
'
xcrun xcresulttool export attachments --path "$work/shots.xcresult" --output-path "$work/out" >/dev/null
python3 - "$work/out" <<'PY'
import json, sys, shutil, pathlib
out = pathlib.Path(sys.argv[1])
for test in json.loads((out / "manifest.json").read_text()):
    lang = "es" if "Spanish" in test["testIdentifier"] else "en"
    for a in test["attachments"]:
        shutil.copy(out / a["exportedFileName"], out / f"program-{lang}.png")
PY
for lang in en es; do
  magick "$work/out/program-$lang.png" -resize 600x "png:-" | cwebp -quiet -q 82 -o "site/assets/shots/$lang/iphone-09-program.webp" -- -
  magick "$work/out/program-$lang.png" -resize 360x "png:-" | cwebp -quiet -q 80 -o "site/assets/shots/$lang/iphone-09-program-360.webp" -- -
done
echo "Wrote site/assets/shots/{en,es}/iphone-09-program{,-360}.webp"
