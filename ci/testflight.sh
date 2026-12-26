#!/bin/bash
#
# Baut ein Release-Archive von "md Viewer" und lädt es zu TestFlight hoch.
#
# Voraussetzungen:
#  1. App-Store-Connect-API-Key (Rolle "App Manager" genügt für den Upload).
#  2. Ein "Apple Distribution"-Zertifikat im Login-Schlüsselbund dieses Macs
#     (`security find-identity -v -p codesigning` muss es zeigen). Backup:
#     ~/Downloads/md-viewer-Apple-Distribution-BACKUP.p12 (das Passwort gehört in den
#     Passwort-Manager, nie hierher – dieses Repo ist öffentlich)
#     – sicher aufbewahren, Apple gibt den privaten Schlüssel nicht erneut aus.
#  3. Installierte App-Store-Provisioning-Profile "md Viewer App Store" und
#     "md Viewer ShareExtension App Store" (in md Viewer/ExportOptions.plist
#     referenziert). Neu erzeugen unter developer.apple.com, wenn das
#     Distribution-Zertifikat wechselt.
#  Cloud Signing (automatisches Erzeugen von Zert/Profil) geht mit einem
#  App-Manager-Key NICHT – dafür bräuchte der API-Key die Rolle "Admin".
#
# Aufruf:
#
#   ci/testflight.sh \
#     --key   /Pfad/zu/AuthKey_XXXXXXXXXX.p8 \
#     --key-id XXXXXXXXXX \
#     --issuer 12345678-1234-1234-1234-1234567890ab
#
# Der Key wird nach ~/.appstoreconnect/private_keys/ kopiert (dort erwartet ihn
# xcodebuild/altool). Nichts davon wird committet.

set -euo pipefail

# Apples `xcodebuild -exportArchive` ruft in `IDEDistributionCreateIPAStep`
# `/usr/bin/rsync` (openrsync) mit alten Flags wie `-E` auf und startet dabei
# serverseitig das erste `rsync` im PATH. Liegt dort ein neueres Homebrew-rsync
# (>= 3.5), kennt das `--extended-attributes` nicht und der Export bricht mit
# "exportArchive Copy failed" ab. Deshalb `/usr/bin` hier nach vorne ziehen,
# damit auf beiden Seiten dasselbe System-rsync benutzt wird.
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

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
XCODE_DIR="$REPO_ROOT/md Viewer"
BUILD_DIR="$REPO_ROOT/build"
ARCHIVE_PATH="$BUILD_DIR/md Viewer.xcarchive"
EXPORT_DIR="$BUILD_DIR/testflight-export"
KEY_DEST_DIR="$HOME/.appstoreconnect/private_keys"

mkdir -p "$KEY_DEST_DIR"
KEY_DEST="$KEY_DEST_DIR/AuthKey_${KEY_ID}.p8"
if [ ! "$KEY_PATH" -ef "$KEY_DEST" ]; then
  cp "$KEY_PATH" "$KEY_DEST"
fi

echo "▸ Archive …"
rm -rf "$ARCHIVE_PATH"
xcodebuild \
  -project "$XCODE_DIR/md Viewer.xcodeproj" \
  -scheme "md Viewer" \
  -configuration Release \
  -destination "generic/platform=iOS" \
  -archivePath "$ARCHIVE_PATH" \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEY_DEST_DIR/AuthKey_${KEY_ID}.p8" \
  -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER_ID" \
  archive

echo "▸ Export + Upload zu App Store Connect …"
rm -rf "$EXPORT_DIR"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportOptionsPlist "$XCODE_DIR/ExportOptions.plist" \
  -exportPath "$EXPORT_DIR" \
  -authenticationKeyPath "$KEY_DEST_DIR/AuthKey_${KEY_ID}.p8" \
  -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER_ID"

echo "✓ Upload angestoßen. Verarbeitung in App Store Connect → TestFlight dauert ein paar Minuten."
