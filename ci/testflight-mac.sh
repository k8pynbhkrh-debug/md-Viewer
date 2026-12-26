#!/bin/bash
#
# Baut ein Release-Archive der Mac-Catalyst-Variante von "md Viewer" und lädt es
# zu App Store Connect / TestFlight (macOS) hoch. Schwesterskript zu
# ci/testflight.sh (iOS) — die Mac-Version wird separat geprüft, kann aber
# parallel zur iOS-Einreichung laufen (Universal Purchase, gleiches Listing).
#
# WICHTIG — eigener Versions-Strang für den Mac:
# Die Xcode-Projekteinstellungen (MARKETING_VERSION / CURRENT_PROJECT_VERSION)
# gehören dem iOS-Strang (aktuell 1.3 / 11). Der Mac App Store hat seinen eigenen
# Strang und startet mit Marketing-Version 1.0. Dieses Skript überschreibt daher
# beim Archivieren MAC_MARKETING_VERSION / MAC_BUILD — nicht die pbxproj ändern.
#
# Build-Nummer: muss innerhalb desselben Marketing-Version-Strangs eindeutig sein
# und wachsen. macOS 1.0 wurde mit Build 15 veröffentlicht; macOS 1.1 startet
# daher bei Build 16. Ein brandneuer Marketing-Version-Strang wird von ASC erst
# nach 20–40 min verarbeitet — nicht wundern, wenn der Build zunächst nicht
# auftaucht.
# Zuletzt hochgeladen: macOS 1.6 (26), eingereicht am 26.12.2026. Default unten vor dem
# nächsten Upload erhöhen (Build ≥ 27).
#
# Zusätzliche Voraussetzungen gegenüber ci/testflight.sh (einmalig, alle per
# App-Store-Connect-API am 2026-09-04 eingerichtet):
#  1. "Mac Installer Distribution"-Zertifikat im Login-Schlüsselbund
#     (`security find-identity -v` zeigt "3rd Party Mac Developer Installer …").
#  2. "Mac Catalyst App Store"-Provisioning-Profile "md Viewer Mac App Store" und
#     "md Viewer ShareExtension Mac App Store" in
#     ~/Library/MobileDevice/Provisioning Profiles/ (siehe ExportOptions-mac.plist).
#  3. Die App ist sandboxed (md Viewer.entitlements / ShareExtension.entitlements)
#     — Pflicht für den Mac App Store.
#  4. ExportOptions-mac.plist pinnt beide Zertifikate per SHA-1 (Xcode-Bug-Umgehung,
#     siehe Kommentar dort).
#
# Aufruf identisch zu ci/testflight.sh:
#
#   ci/testflight-mac.sh \
#     --key   /Pfad/zu/AuthKey_XXXXXXXXXX.p8 \
#     --key-id XXXXXXXXXX \
#     --issuer 12345678-1234-1234-1234-1234567890ab

set -euo pipefail

# Siehe ci/testflight.sh: `xcodebuild -exportArchive` bricht mit
# "exportArchive Copy failed" ab, wenn ein neueres Homebrew-rsync (>= 3.5) im
# PATH vor `/usr/bin/rsync` liegt. `/usr/bin` nach vorne ziehen.
export PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

KEY_PATH="" ; KEY_ID="" ; ISSUER_ID=""
while [ $# -gt 0 ]; do
  case "$1" in
    --key)    KEY_PATH="$2" ; shift 2 ;;
    --key-id) KEY_ID="$2"   ; shift 2 ;;
    --issuer) ISSUER_ID="$2"; shift 2 ;;
    *) echo "Unbekanntes Argument: $1" ; exit 2 ;;
  esac
done

if [ -z "$KEY_PATH" ] || [ -z "$KEY_ID" ] || [ -z "$ISSUER_ID" ]; then
  echo "Fehlt: --key / --key-id / --issuer" ; exit 2
fi

MAC_MARKETING_VERSION="${MAC_MARKETING_VERSION:-1.6}"
MAC_BUILD="${MAC_BUILD:-26}"
# Älteste unterstützte macOS-Version (entspricht iOS 17). Ohne die Angabe setzt
# Xcode 27.2 sie auf 27.2, die App liefe dann auf älteren Macs nicht mehr.
MAC_MIN_OS="14.0"

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
XCODE_DIR="$REPO_ROOT/md Viewer"
BUILD_DIR="$REPO_ROOT/build"
ARCHIVE_PATH="$BUILD_DIR/md Viewer (Mac).xcarchive"
EXPORT_DIR="$BUILD_DIR/testflight-export-mac"
KEY_DEST_DIR="$HOME/.appstoreconnect/private_keys"

mkdir -p "$KEY_DEST_DIR"
KEY_DEST="$KEY_DEST_DIR/AuthKey_${KEY_ID}.p8"
if [ ! "$KEY_PATH" -ef "$KEY_DEST" ]; then
  cp "$KEY_PATH" "$KEY_DEST"
fi

echo "▸ Archive (Mac Catalyst) — Version $MAC_MARKETING_VERSION ($MAC_BUILD) …"
rm -rf "$ARCHIVE_PATH"
xcodebuild \
  -project "$XCODE_DIR/md Viewer.xcodeproj" \
  -scheme "md Viewer" \
  -configuration Release \
  -destination "generic/platform=macOS,variant=Mac Catalyst" \
  -archivePath "$ARCHIVE_PATH" \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEY_DEST_DIR/AuthKey_${KEY_ID}.p8" \
  -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER_ID" \
  MARKETING_VERSION="$MAC_MARKETING_VERSION" \
  CURRENT_PROJECT_VERSION="$MAC_BUILD" \
  MACOSX_DEPLOYMENT_TARGET="$MAC_MIN_OS" \
  archive

# Nachbedingung: App und Share Extension tragen Mindestversion, Version und Build
# wie verlangt. Sonst kein Upload.
APP="$ARCHIVE_PATH/Products/Applications/md Viewer.app"
PLISTS=("$APP/Contents/Info.plist")
for x in "$APP"/Contents/PlugIns/*.appex; do PLISTS+=("$x/Contents/Info.plist"); done
[ "${#PLISTS[@]}" -ge 2 ] || { echo "✗ Share Extension fehlt im Archive"; exit 1; }
for plist in "${PLISTS[@]}"; do
  for want in "LSMinimumSystemVersion=$MAC_MIN_OS" \
              "CFBundleShortVersionString=$MAC_MARKETING_VERSION" \
              "CFBundleVersion=$MAC_BUILD"; do
    got="$(/usr/libexec/PlistBuddy -c "Print :${want%%=*}" "$plist")"
    [ "$got" = "${want#*=}" ] || { echo "✗ $plist: ${want%%=*} ist $got, erwartet ${want#*=}"; exit 1; }
  done
done
echo "✓ Archive geprüft: ab macOS $MAC_MIN_OS, Version $MAC_MARKETING_VERSION ($MAC_BUILD)"

echo "▸ Export + Upload zu App Store Connect …"
rm -rf "$EXPORT_DIR"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportOptionsPlist "$XCODE_DIR/ExportOptions-mac.plist" \
  -exportPath "$EXPORT_DIR" \
  -authenticationKeyPath "$KEY_DEST_DIR/AuthKey_${KEY_ID}.p8" \
  -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER_ID"

echo "✓ Upload angestoßen. Verarbeitung in App Store Connect → TestFlight (macOS) dauert ein paar Minuten."
