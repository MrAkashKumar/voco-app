#!/bin/bash
# Run only against a simulator, never an attached physical device.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app/Contents/Developer ]]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
if ! xcrun --find simctl >/dev/null 2>&1; then
  echo "Install full Xcode, finish first launch and add an iOS Simulator runtime." >&2
  exit 1
fi
xcodebuild -version
device=$(xcrun simctl list devices available --json | python3 -c '
import json, sys
devices = [d for runtime, group in json.load(sys.stdin)["devices"].items()
           if ".iOS-" in runtime for d in group if d["name"].startswith("iPhone")]
if len(sys.argv)>1:
    devices = [d for d in devices if d["udid"] == sys.argv[1]]
if not devices:
    sys.exit("No matching iPhone. Check xcrun simctl list devices available.")
print(next((d for d in devices if d["state"]=="Booted"), devices[-1])["udid"])
' "$@")
xcrun simctl bootstatus "$device" -b
# Install the preview before granting recording access. Restrict this to
# the selected simulator and application, including when a UDID was supplied.
flutter build ios --simulator --debug --flavor preview
app=build/ios/iphonesimulator/Runner.app
bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
[[ "$bundle" == app.voco.voco.preview ]] || { echo "Unexpected preview bundle" >&2; exit 1; }
xcrun simctl install "$device" "$app"
xcrun simctl privacy "$device" grant microphone "$bundle"
log=$(mktemp -t voco-iphone)
echo "Simulator audit log: $log"
flutter test integration_test/all_views_test.dart --flavor preview -d "$device" -r expanded 2>&1 | tee "$log"
python3 - "$log" <<'PYTHON'
import json, sys
from collections import Counter
expected = [f"{n:02}{k}" for n in range(1,31) for k in ("ab" if n == 29 else "abc")]
ids = [json.loads(line.split("VIEW ", 1)[1])[0] for line in open(sys.argv[1]) if "VIEW [" in line]
if Counter(ids) != Counter(expected):
    sys.exit("Incomplete simulator view coverage. Check the audit log.")
print("All 89 view IDs present.")
PYTHON
for edition in preview store; do
  flutter test integration_test/offline_test.dart --flavor "$edition" -d "$device" -r expanded
done
