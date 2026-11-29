#!/bin/zsh
# Builds dist/Tynda-<version>.dmg: the app, ready to drag into Applications.
# Unlike a build from source, this app carries uv and installs its speech engine by itself.
#
#   tools/make_dmg.sh
#
# On a Mac with an Apple "Developer ID Application" certificate the app and the image are signed with it,
# sent to Apple's notary service and the ticket is stapled to the image, so that it opens on any Mac
# without a warning. The notary service needs credentials saved once in the keychain:
#
#   xcrun notarytool store-credentials markerloop-notary --apple-id <Apple ID> --team-id <Team ID>
#
# (it asks for an app-specific password from account.apple.com). Another profile name: TYNDA_NOTARY_PROFILE.
# Without the certificate the image is built as before, ad-hoc signed.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="$(cat VERSION)"
UV_VERSION=0.11.6
UV_SHA256=4b69a4e366ec38cd5f305707de95e12951181c448679a00dce2a78868dfc9f5b
OUT="dist/Tynda-$VERSION.dmg"

say_step() { print -P "%B==> $1%b"; }

say_step "uv $UV_VERSION (travels inside the app)"
mkdir -p vendor dist
if ! vendor/uv --version 2>/dev/null | grep -q " $UV_VERSION "; then
  TMP="$(mktemp -d)"
  curl -fsSL "https://github.com/astral-sh/uv/releases/download/$UV_VERSION/uv-aarch64-apple-darwin.tar.gz" -o "$TMP/uv.tar.gz"
  echo "$UV_SHA256  $TMP/uv.tar.gz" | shasum -a 256 -c -
  tar -xzf "$TMP/uv.tar.gz" -C "$TMP"
  cp "$TMP/uv-aarch64-apple-darwin/uv" vendor/uv
  rm -rf "$TMP"
fi

say_step "Building the app"
./build.sh

say_step "Drawing the window picture"
WORK="$(mktemp -d)"
clang -fobjc-arc -O2 -framework Cocoa tools/make_dmg_background.m -o "$WORK/make_bg"
"$WORK/make_bg" "$WORK/bg.png" 1
"$WORK/make_bg" "$WORK/bg@2x.png" 2
tiffutil -cathidpicheck "$WORK/bg.png" "$WORK/bg@2x.png" -out "$WORK/background.tiff" 2>/dev/null

say_step "Packing $OUT"
rm -f "$OUT"
vendor/uv tool run --quiet dmgbuild@2.0.0 -s tools/dmg_settings.py -D app=Tynda.app -D background="$WORK/background.tiff" "Tynda" "$OUT"
SIGN_ID="${TYNDA_SIGN_IDENTITY-$(security find-identity -v -p codesigning 2>/dev/null | sed -n 's/.*"\(Developer ID Application: [^"]*\)".*/\1/p' | head -1)}"
PROFILE="${TYNDA_NOTARY_PROFILE:-markerloop-notary}"
if [[ -n "$SIGN_ID" && "$SIGN_ID" != "-" ]]; then
  say_step "Signing the image as $SIGN_ID"
  codesign --force --sign "$SIGN_ID" --timestamp "$OUT"
  say_step "Apple's notary service (a few minutes)"
  LOG="$WORK/notary.json"
  xcrun notarytool submit "$OUT" --keychain-profile "$PROFILE" --wait --output-format json > "$LOG" || true
  if ! grep -q '"status":"Accepted"' "$LOG"; then
    cat "$LOG"; echo
    ID="$(sed -n 's/.*"id":"\([^"]*\)".*/\1/p' "$LOG")"
    [[ -n "$ID" ]] && xcrun notarytool log "$ID" --keychain-profile "$PROFILE" || true
    echo "The notary service did not accept $OUT." >&2; exit 1
  fi
  xcrun stapler staple "$OUT"
  say_step "Checking what a downloaded copy will meet"
  xcrun stapler validate "$OUT"
  spctl -a -vv -t open --context context:primary-signature "$OUT"
  MNT="$(mktemp -d)"
  hdiutil attach "$OUT" -nobrowse -readonly -mountpoint "$MNT" >/dev/null
  codesign --verify --deep --strict --verbose=2 "$MNT/Tynda.app"
  spctl -a -vv "$MNT/Tynda.app"
  hdiutil detach "$MNT" >/dev/null
else
  echo "No Developer ID certificate here: the image is not signed by Apple's rules and not notarized."
fi
rm -rf "$WORK" Tynda.app   # leave one copy on the Mac, or Spotlight and Launchpad show Tynda twice

echo
echo "Built $PWD/$OUT ($(du -h "$OUT" | cut -f1 | tr -d ' '))"
shasum -a 256 "$OUT"
