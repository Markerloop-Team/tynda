#!/bin/zsh
# Builds Tynda.app next to this script. Needs only the Xcode Command Line Tools (clang).
set -euo pipefail
cd "$(dirname "$0")"
APP=Tynda.app
VERSION="$(cat VERSION)"   # the one place the version lives
rm -rf Tynda.app   # start clean, so nothing from an older build rides along
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
clang -fobjc-arc -O2 -Wall -mmacosx-version-min=14.0 \
  -framework Cocoa -framework Carbon -framework ApplicationServices -framework AVFoundation -framework ServiceManagement -framework QuartzCore -framework Security \
  Sources/main.m -o "$APP/Contents/MacOS/Tynda"
cp dictate_server.py kazakh_model.py setup_engine.sh engine-requirements.txt Resources/AppIcon.icns "$APP/Contents/Resources/"
# The downloadable build carries uv, so that the app can install its speech engine without Homebrew.
# tools/make_dmg.sh puts it into vendor/; a plain build from source goes without it.
if [[ -f vendor/uv ]]; then cp vendor/uv "$APP/Contents/Resources/uv"; fi
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Tynda</string>
  <key>CFBundleIdentifier</key><string>app.tynda.mac</string>
  <key>CFBundleExecutable</key><string>Tynda</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSMicrophoneUsageDescription</key><string>Tynda listens to your voice to type what you say.</string>
</dict>
</plist>
EOF
# With an Apple "Developer ID Application" certificate in the keychain (or its name in TYNDA_SIGN_IDENTITY)
# the app is signed for distribution: hardened runtime, a secure timestamp and the one entitlement Tynda
# needs under the hardened runtime, the microphone. macOS then sees every build as the same app and its
# permissions stay. Without the certificate the signature is ad-hoc: enough to run on this Mac, but
# permissions have to be granted again after each build.
SIGN_ID="${TYNDA_SIGN_IDENTITY-$(security find-identity -v -p codesigning 2>/dev/null | sed -n 's/.*"\(Developer ID Application: [^"]*\)".*/\1/p' | head -1)}"
if [[ -n "$SIGN_ID" ]]; then
  STAMP=(--timestamp)
  [[ "$SIGN_ID" == "-" ]] && STAMP=()   # TYNDA_SIGN_IDENTITY=- rehearses the hardened build without a certificate
  # uv is a program of its own inside the app; the notary service wants every program signed the same way.
  if [[ -f "$APP/Contents/Resources/uv" ]]; then
    codesign --force --sign "$SIGN_ID" --options runtime "${STAMP[@]}" --identifier app.tynda.mac.uv "$APP/Contents/Resources/uv"
  fi
  codesign --force --sign "$SIGN_ID" --options runtime "${STAMP[@]}" --entitlements Resources/Tynda.entitlements --identifier app.tynda.mac "$APP"
  codesign --verify --deep --strict "$APP"
else
  codesign --force --sign - --identifier app.tynda.mac "$APP"
fi
echo "Built $PWD/$APP"
