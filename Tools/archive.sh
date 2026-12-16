#!/usr/bin/env bash
# Archives Forge for the App Store and exports (or uploads) it for TestFlight.
#
#   Tools/archive.sh            archive + export build/export/Forge.ipa (nothing leaves the Mac)
#   Tools/archive.sh --upload   archive + upload the build to App Store Connect (TestFlight)
#
# Signing is automatic with team SM3MGV3PY8, so Xcode must be signed in to that Apple Account
# (Xcode → Settings → Accounts). The upload needs the app record to exist in App Store Connect.
#
# Every upload needs a new build number. It defaults to the current date and time (yyMMddHHmm, so
# it always increases) and applies to the app and the widget at once; set BUILD_NUMBER to choose
# one. The version shown to users stays MARKETING_VERSION from project.yml.
set -euo pipefail

cd "$(dirname "$0")/.."

upload=false
[[ "${1:-}" == "--upload" ]] && upload=true

build_number="${BUILD_NUMBER:-$(date +%y%m%d%H%M)}"
archive="build/Forge.xcarchive"
export_dir="build/export"
options="build/ExportOptions.plist"

if [[ ! -f Config/Secrets.xcconfig ]]; then
  echo "archive: Config/Secrets.xcconfig is missing — this build ships with analytics and crash"
  echo "         reporting switched off. Copy Config/Secrets.example.xcconfig to add the keys."
fi

mkdir -p build
rm -rf "$archive" "$export_dir"

destination="export"
$upload && destination="upload"
cat >"$options" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>${destination}</string>
  <key>teamID</key><string>SM3MGV3PY8</string>
  <key>signingStyle</key><string>automatic</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
  <key>testFlightInternalTestingOnly</key><false/>
</dict>
</plist>
PLIST

echo "archive: Forge build ${build_number}"
xcodebuild archive \
  -project GymApp.xcodeproj \
  -scheme GymApp \
  -configuration Release \
  -destination "generic/platform=iOS" \
  -archivePath "$archive" \
  -allowProvisioningUpdates \
  CURRENT_PROJECT_VERSION="$build_number" \
  | grep -E "error:|warning: .*(signing|provision)|ARCHIVE (SUCCEEDED|FAILED)" || true

[[ -d "$archive" ]] || { echo "archive: failed, see the xcodebuild output above"; exit 1; }

export_log="build/export.log"
xcodebuild -exportArchive \
  -archivePath "$archive" \
  -exportPath "$export_dir" \
  -exportOptionsPlist "$options" \
  -allowProvisioningUpdates >"$export_log" 2>&1 || true
grep -E -A2 "error:|EXPORT (SUCCEEDED|FAILED)" "$export_log" || true
if ! grep -q "EXPORT SUCCEEDED" "$export_log"; then
  echo "archive: export/upload failed (full log: $export_log)."
  if grep -q "App record .* not found" "$export_log"; then
    echo "         Create the app in App Store Connect (bundle com.alejandronewport.forge) and retry."
  fi
  exit 1
fi

if $upload; then
  echo "archive: uploaded build ${build_number}. It appears in App Store Connect → TestFlight after"
  echo "         Apple finishes processing (usually 5–30 minutes)."
else
  ls "$export_dir"/*.ipa >/dev/null 2>&1 || { echo "archive: export failed"; exit 1; }
  echo "archive: $(ls "$export_dir"/*.ipa) is ready. Upload it with Tools/archive.sh --upload,"
  echo "         Xcode's Organizer or the Transporter app."
fi

# Crash symbols for Sentry, when configured (skips itself otherwise).
Tools/upload-dsyms.sh "$archive" || true
