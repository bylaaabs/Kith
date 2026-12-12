#!/usr/bin/env bash
# Archiva, firma y sube Kith a App Store Connect para TestFlight. El equipo y el bundle id salen de
# Config/Signing.xcconfig (DEVELOPMENT_TEAM, KITH_BUNDLE_ID), que Config/Signing.local.xcconfig puede
# cambiar. Si en este Mac están el certificado "Apple Distribution" y el perfil App Store
# "kith appstore" de ese equipo, firma a mano con ellos; si no, firma automática con la cuenta de
# Xcode (-allowProvisioningUpdates), que crea o descarga lo que haga falta.
#
#   ios/scripts/testflight.sh             comprueba, archiva y sube
#   ios/scripts/testflight.sh --export    comprueba, archiva y deja el .ipa (súbelo con Transporter)
#
# El número de build es el número de commits de HEAD, así cada subida desde un commit nuevo es única;
# BUILD_NUMBER=<n> lo cambia para volver a subir el mismo commit. SKIP_TESTS=1 se salta los tests.
#
# SERVER_URL=https://… cambia el servidor de esta build sin tocar ningún archivo (por defecto, el de Release
# en Config/Kith.xcconfig). Antes de archivar se comprueba que ese servidor responde en /api/salud:
#   SERVER_URL=https://kith.antonioriveroto.com ios/scripts/testflight.sh
set -euo pipefail

cd "$(dirname "$0")/../.."
PROFILE="kith appstore"
DESTINATION=upload
[[ "${1:-}" == "--export" ]] && DESTINATION=export
BUILD_NUMBER="${BUILD_NUMBER:-$(git rev-list --count HEAD)}"
OUT="ios/build/testflight/$BUILD_NUMBER"
step() { printf '\n== %s\n' "$1"; }
fail() { printf 'FALTA: %s\n' "$1" >&2; exit 1; }

step "requisitos"
command -v xcodegen >/dev/null || fail "xcodegen (brew install xcodegen)"

# Lo que no está en un commit no se puede rastrear en TestFlight.
if [[ -n "$(git status --porcelain -- ios)" ]]; then
  fail "commit de los cambios en ios/ (el build tiene que corresponder a un commit)"
fi

(cd ios && xcodegen generate --quiet)

# Equipo y bundle id tal como los resuelve Xcode con los xcconfig (incluido Signing.local.xcconfig).
SETTINGS=$(xcodebuild -project ios/Kith.xcodeproj -target Kith -configuration Release -showBuildSettings 2>/dev/null)
setting() { awk -v k="$1" '$1 == k && $2 == "=" { print $3; exit }' <<<"$SETTINGS"; }
TEAM=$(setting DEVELOPMENT_TEAM)
BUNDLE_ID=$(setting PRODUCT_BUNDLE_IDENTIFIER)
[[ -n "$TEAM" && -n "$BUNDLE_ID" ]] || fail "DEVELOPMENT_TEAM y KITH_BUNDLE_ID en ios/Config/Signing.xcconfig"
echo "equipo: $TEAM  bundle id: $BUNDLE_ID"

PROFILE_FOUND=""
for dir in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles" "$HOME/Library/MobileDevice/Provisioning Profiles"; do
  [[ -d "$dir" ]] || continue
  for f in "$dir"/*.mobileprovision; do
    [[ -e "$f" ]] || continue
    plist=$(security cms -D -i "$f" 2>/dev/null) || continue
    name=$(/usr/libexec/PlistBuddy -c "Print :Name" /dev/stdin <<<"$plist" 2>/dev/null || true)
    team=$(/usr/libexec/PlistBuddy -c "Print :TeamIdentifier:0" /dev/stdin <<<"$plist" 2>/dev/null || true)
    if [[ "$name" == "$PROFILE" && "$team" == "$TEAM" ]]; then PROFILE_FOUND="$f"; break 2; fi
  done
done
if [[ -n "$PROFILE_FOUND" ]] && security find-identity -v -p codesigning | grep -q "Apple Distribution"; then
  SIGNING=manual
  echo "firma manual con el perfil: $PROFILE_FOUND"
else
  SIGNING=automatic
  echo "sin perfil \"$PROFILE\" o certificado Apple Distribution del equipo $TEAM: firma automática con la cuenta de Xcode."
  echo "Hace falta esa cuenta en Xcode > Settings > Accounts y la app $BUNDLE_ID creada en App Store Connect."
fi
# Release firma a mano en project.yml; en automática se pisa desde la línea de comandos.
ARCHIVE_SIGNING=()
[[ "$SIGNING" == automatic ]] && ARCHIVE_SIGNING=(CODE_SIGN_STYLE=Automatic "CODE_SIGN_IDENTITY=Apple Development" PROVISIONING_PROFILE_SPECIFIER= -allowProvisioningUpdates)

mkdir -p ios/build
if [[ "${SKIP_TESTS:-}" != 1 ]]; then
  step "tests"
  SIM=$(xcrun simctl list devices available | grep -m1 -oE "iPhone[^(]*\(([0-9A-F-]{36})\)" | grep -oE "[0-9A-F-]{36}" || true)
  if [[ -n "$SIM" ]]; then
    xcodebuild -project ios/Kith.xcodeproj -scheme Kith -destination "id=$SIM" \
      -derivedDataPath ios/build/TestDerivedData test > "ios/build/tests.log" 2>&1 \
      || { grep -E "error:|failed" ios/build/tests.log | head -20 >&2; fail "que pasen los tests (ios/build/tests.log)"; }
  else
    echo "sin simulador de iPhone: me salto los tests"
  fi
fi

# Servidor de esta build: SERVER_URL o el de Release. Una build que no llega a su servidor no se sube.
SERVER_URL="${SERVER_URL:-$(sed -n 's/^ *KITH_SERVER_URL = //p' <<<"$SETTINGS" | head -1)}"
SERVER_ARG=()
[[ -n "${SERVER_URL:-}" ]] && SERVER_ARG=("KITH_SERVER_URL=$SERVER_URL")
step "servidor: $SERVER_URL"
SALUD=$(curl -fsS -m 10 "$SERVER_URL/api/salud" 2>/dev/null) || fail "que $SERVER_URL/api/salud responda (o pon SERVER_URL=…)"
echo "$SALUD"

step "archivar $(git rev-parse --short HEAD) como build $BUILD_NUMBER"
rm -rf "$OUT"
mkdir -p "$OUT"
xcodebuild -project ios/Kith.xcodeproj -scheme Kith -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$OUT/Kith.xcarchive" \
  -derivedDataPath ios/build/TestFlightDerivedData CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  ${SERVER_ARG[@]+"${SERVER_ARG[@]}"} ${ARCHIVE_SIGNING[@]+"${ARCHIVE_SIGNING[@]}"} archive > "$OUT/archive.log" 2>&1 || { grep -E "error:" "$OUT/archive.log" | head -20 >&2; echo "falló el archivado: $OUT/archive.log" >&2; exit 1; }

step "$DESTINATION"
if [[ "$SIGNING" == manual ]]; then
  SIGNING_OPTIONS="<key>signingStyle</key><string>manual</string>
  <key>signingCertificate</key><string>Apple Distribution</string>
  <key>provisioningProfiles</key>
  <dict>
    <key>$BUNDLE_ID</key><string>$PROFILE</string>
  </dict>"
  EXPORT_SIGNING=()
else
  SIGNING_OPTIONS="<key>signingStyle</key><string>automatic</string>"
  EXPORT_SIGNING=(-allowProvisioningUpdates)
fi
cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>$DESTINATION</string>
  <key>teamID</key><string>$TEAM</string>
  $SIGNING_OPTIONS
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict>
</plist>
PLIST
xcodebuild -exportArchive -archivePath "$OUT/Kith.xcarchive" -exportPath "$OUT" \
  -exportOptionsPlist "$OUT/ExportOptions.plist" ${EXPORT_SIGNING[@]+"${EXPORT_SIGNING[@]}"} \
  > "$OUT/export.log" 2>&1 || { grep -E "error:|Error" "$OUT/export.log" | head -20 >&2; echo "falló $DESTINATION: $OUT/export.log" >&2; [[ "$DESTINATION" == upload ]] && echo "si la cuenta de Xcode no puede subir: ios/scripts/testflight.sh --export y Transporter" >&2; exit 1; }

if [[ "$DESTINATION" == upload ]]; then
  echo "subido el build $BUILD_NUMBER. App Store Connect lo procesa en unos minutos; responde a las"
  echo "preguntas de cifrado del build (ITSAppUsesNonExemptEncryption ya es NO) y añádelo al grupo interno de TestFlight."
else
  echo "exportado: $OUT/Kith.ipa"
fi
