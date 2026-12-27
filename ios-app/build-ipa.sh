#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "XcodeGen is required. Install it with: brew install xcodegen" >&2
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "This build requires macOS and Xcode." >&2
  exit 1
fi

rm -rf build/PizzApp.xcarchive build/Payload build/PizzApp-unsigned.ipa
mkdir -p build
xcodegen generate --spec project.yml

xcodebuild \
  -project PizzApp.xcodeproj \
  -scheme PizzApp \
  -configuration Release \
  -destination "generic/platform=iOS" \
  -archivePath build/PizzApp.xcarchive \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  archive

APP_PATH="build/PizzApp.xcarchive/Products/Applications/PizzApp.app"
if [[ ! -d "$APP_PATH" || ! -f "$APP_PATH/Info.plist" ]]; then
  echo "Archived PizzApp.app or Info.plist is missing." >&2
  exit 1
fi

EXECUTABLE=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APP_PATH/Info.plist")
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP_PATH/Info.plist")
if [[ -z "$EXECUTABLE" || ! -f "$APP_PATH/$EXECUTABLE" || "$BUNDLE_ID" != "com.rekinludojad.pizzapp" ]]; then
  echo "Invalid app bundle: executable or expected bundle identifier is missing." >&2
  exit 1
fi

mkdir -p build/Payload
/usr/bin/ditto "$APP_PATH" build/Payload/PizzApp.app

# IPA must have Payload/PizzApp.app at the ZIP root, not build/Payload/...
(
  cd build
  /usr/bin/ditto -c -k --sequesterRsrc --keepParent Payload PizzApp-unsigned.ipa
)

if ! /usr/bin/unzip -Z1 build/PizzApp-unsigned.ipa | grep -Fxq 'Payload/PizzApp.app/Info.plist'; then
  echo "IPA validation failed: Payload/PizzApp.app/Info.plist is not at the archive root." >&2
  /usr/bin/unzip -Z1 build/PizzApp-unsigned.ipa >&2
  exit 1
fi

if ! /usr/bin/unzip -Z1 build/PizzApp-unsigned.ipa | grep -Fxq "Payload/PizzApp.app/$EXECUTABLE"; then
  echo "IPA validation failed: app executable is missing from the archive." >&2
  exit 1
fi

echo "Validated IPA: $(pwd)/build/PizzApp-unsigned.ipa"
echo "Bundle ID: $BUNDLE_ID"

# Rebuild trigger: use macOS 15 runner and validate archive layout before publishing.
