#!/usr/bin/env bash
# Uploads an archive's dSYMs to Sentry so crash reports are symbolicated.
#
#   SENTRY_AUTH_TOKEN=… SENTRY_ORG=… SENTRY_PROJECT=… Tools/upload-dsyms.sh [path/to/Forge.xcarchive]
#
# Without an archive path it uses the newest archive in Xcode's Archives folder. Without all three
# variables, or without `sentry-cli` (brew install getsentry/tools/sentry-cli), it explains what is
# missing and exits 0: a build without crash reporting configured is a valid build. The token is
# read from the environment only — never put it in the repository, an xcconfig or the app.
set -euo pipefail

missing=()
for var in SENTRY_AUTH_TOKEN SENTRY_ORG SENTRY_PROJECT; do
  [[ -n "${!var:-}" ]] || missing+=("$var")
done
if (( ${#missing[@]} )); then
  echo "upload-dsyms: skipped — not set: ${missing[*]}"
  exit 0
fi
if ! command -v sentry-cli >/dev/null; then
  echo "upload-dsyms: skipped — sentry-cli is not installed (brew install getsentry/tools/sentry-cli)"
  exit 0
fi

archive="${1:-}"
if [[ -z "$archive" ]]; then
  archive="$(find "$HOME/Library/Developer/Xcode/Archives" -name '*.xcarchive' -maxdepth 2 -print0 2>/dev/null \
    | xargs -0 ls -dt 2>/dev/null | head -1 || true)"
fi
if [[ -z "$archive" || ! -d "$archive/dSYMs" ]]; then
  echo "upload-dsyms: no archive with a dSYMs folder found${archive:+ at $archive}" >&2
  exit 1
fi

echo "upload-dsyms: uploading $archive/dSYMs to $SENTRY_ORG/$SENTRY_PROJECT"
# The EU region needs SENTRY_URL=https://de.sentry.io in the environment.
sentry-cli debug-files upload --include-sources "$archive/dSYMs"
