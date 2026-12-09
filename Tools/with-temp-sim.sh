#!/bin/bash
# with-temp-sim.sh — Runs a command against a throwaway simulator, then deletes it.
#
# Creates a fresh simulator of the given device type on the newest installed iOS runtime, exports
# its UDID as SIM_UDID, runs the command, and always shuts the simulator down and deletes it — on
# success, failure or Ctrl-C. Only the simulator it created is ever touched.
#
# Usage: Tools/with-temp-sim.sh "iPhone 17 Pro" -- xcodebuild test ... -destination "id=\$SIM_UDID"
#        Tools/with-temp-sim.sh "iPad Air 11-inch (M4)" --boot -- ./some-script.sh
#   --boot   boot the simulator (and wait for it) before running the command
set -euo pipefail

DEVICE_TYPE="${1:?device type name, e.g. \"iPhone 17 Pro\"}"
shift
BOOT=0
if [ "${1:-}" = "--boot" ]; then BOOT=1; shift; fi
[ "${1:-}" = "--" ] && shift

# Newest iOS runtime that supports this device type (some runtimes ship for a single device only).
RUNTIME="$(xcrun simctl list runtimes available -j | python3 -c '
import json, sys
name = sys.argv[1]
rts = [r for r in json.load(sys.stdin)["runtimes"]
       if r["platform"] == "iOS" and r["isAvailable"]
       and any(d["name"] == name for d in r.get("supportedDeviceTypes", []))]
rts.sort(key=lambda r: [int(p) for p in r["version"].split(".")])
print(rts[-1]["identifier"])' "$DEVICE_TYPE")"

SIM_UDID="$(xcrun simctl create "Forge-temp-$$" "$DEVICE_TYPE" "$RUNTIME")"
export SIM_UDID
echo "with-temp-sim: created $DEVICE_TYPE ($SIM_UDID)" >&2

cleanup() {
    xcrun simctl shutdown "$SIM_UDID" >/dev/null 2>&1 || true
    xcrun simctl delete "$SIM_UDID" >/dev/null 2>&1 || true
    echo "with-temp-sim: deleted $SIM_UDID" >&2
}
trap cleanup EXIT INT TERM

if [ "$BOOT" = 1 ]; then
    xcrun simctl boot "$SIM_UDID"
    xcrun simctl bootstatus "$SIM_UDID" -b >/dev/null
fi

"$@"
