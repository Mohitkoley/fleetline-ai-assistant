#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p artifacts
xcodebuild -version | tee artifacts/xcode-version.txt
xcodegen generate
xcodebuild -list -project FleetAssistant.xcodeproj | tee artifacts/schemes.txt
xcrun simctl list devices available | tee artifacts/simulators.txt
SIM_ID="$(python3 scripts/select_simulator.py)"
printf '%s\n' "$SIM_ID" > artifacts/simulator-id.txt
xcrun simctl boot "$SIM_ID" 2>/dev/null || true
xcrun simctl bootstatus "$SIM_ID" -b
# No provisioning profile or App Store credentials are needed for simulator tests.
xcodebuild test \
    -project FleetAssistant.xcodeproj \
    -scheme FleetAssistant \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=$SIM_ID" \
    -derivedDataPath DerivedData \
    -resultBundlePath artifacts/FleetAssistant.xcresult \
    -parallel-testing-enabled NO \
    CODE_SIGNING_ALLOWED=NO \
    | tee artifacts/xcodebuild.log
APP="DerivedData/Build/Products/Debug-iphonesimulator/FleetAssistant.app"
test -d "$APP"
xcrun simctl install "$SIM_ID" "$APP"
xcrun simctl launch "$SIM_ID" com.example.fleetline.assistant
sleep 2
xcrun simctl io "$SIM_ID" screenshot artifacts/native-manifest.png
ditto -c -k --keepParent "$APP" artifacts/FleetAssistant-simulator.zip
