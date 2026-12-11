#!/bin/bash
# Builds/packages locally; does not install or replace any app in Applications.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT_DIR="$PWD"
MODE="${1:---run}"
case "$MODE" in --run|--build-only|--verify|--debug|--logs|--telemetry) ;; *) echo 'Uso: script/build_and_run.sh [--build-only|--verify|--debug|--logs|--telemetry]' >&2; exit 2;; esac
SDK_PATH="${BAEL_SDK:-/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk}"
if [[ ! -d "$SDK_PATH" ]]; then SDK_PATH="$(xcrun --show-sdk-path)"; fi
export SDKROOT="$SDK_PATH"
SCRATCH_PATH="${BAEL_SCRATCH_PATH:-$PWD/.build}"
CONFIGURATION=debug
if [[ "${RELEASE:-0}" == 1 ]]; then CONFIGURATION=release; fi
swift build --scratch-path "$SCRATCH_PATH" --sdk "$SDK_PATH" --disable-sandbox -c "$CONFIGURATION" -j 4 --product Bael
BIN_DIR="$(swift build --scratch-path "$SCRATCH_PATH" --sdk "$SDK_PATH" -c "$CONFIGURATION" --show-bin-path)"
if [[ ! -f Resources/AppIcon.icns ]]; then ./script/make_brand.sh; fi
STAGE_DIR="$(mktemp -d /private/tmp/bael-stage.XXXXXX)"
trap 'rm -rf "$STAGE_DIR"' EXIT
BUNDLE="$STAGE_DIR/Bael.app"
mkdir -p "$BUNDLE/Contents/MacOS" "$BUNDLE/Contents/Resources" dist
cp "$BIN_DIR/Bael" "$BUNDLE/Contents/MacOS/Bael"
cp -R "$BIN_DIR/BAEL_BaelCore.bundle" "$BUNDLE/Contents/Resources/"
cp Resources/AppIcon.icns THIRD_PARTY_LICENSES.md "$BUNDLE/Contents/Resources/"
if [[ -d "$BIN_DIR/ZIPFoundation_ZIPFoundation.bundle" ]]; then cp -R "$BIN_DIR/ZIPFoundation_ZIPFoundation.bundle" "$BUNDLE/Contents/Resources/"; fi
cat > "$BUNDLE/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Bael</string>
<key>CFBundleIdentifier</key><string>cl.sebastian.Bael</string>
<key>CFBundleName</key><string>Bael</string>
<key>CFBundleDisplayName</key><string>Bael</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.6.0</string>
<key>CFBundleVersion</key><string>7</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSPrincipalClass</key><string>NSApplication</string>
<key>CFBundleDevelopmentRegion</key><string>es</string>
<key>CFBundleLocalizations</key><array><string>es</string><string>en</string></array>
<key>NSHumanReadableCopyright</key><string>Creado por Sebastián Pastén F.</string>
<key>CFBundleDocumentTypes</key><array><dict>
<key>CFBundleTypeName</key><string>Bael Vault</string><key>CFBundleTypeRole</key><string>Editor</string>
<key>LSHandlerRank</key><string>Owner</string><key>LSItemContentTypes</key><array><string>cl.sebastian.bael.vault</string></array>
</dict></array>
<key>UTExportedTypeDeclarations</key><array>
<dict><key>UTTypeIdentifier</key><string>cl.sebastian.bael.vault</string><key>UTTypeConformsTo</key><array><string>public.data</string></array><key>UTTypeDescription</key><string>Bóveda cifrada Bael</string><key>UTTypeTagSpecification</key><dict><key>public.filename-extension</key><array><string>bael</string></array></dict></dict>
<dict><key>UTTypeIdentifier</key><string>cl.sebastian.bael.backup</string><key>UTTypeConformsTo</key><array><string>public.data</string></array><key>UTTypeDescription</key><string>Respaldo cifrado Bael</string><key>UTTypeTagSpecification</key><dict><key>public.filename-extension</key><array><string>baelbackup</string></array></dict></dict>
</array>
</dict></plist>
PLIST
/usr/bin/xattr -cr "$BUNDLE"
/usr/bin/codesign --force --sign - --options runtime --entitlements script/Bael.entitlements "$BUNDLE"
/usr/bin/codesign --verify --deep --strict "$BUNDLE"
/usr/bin/ditto --norsrc --noextattr -c -k --keepParent "$BUNDLE" "$ROOT_DIR/dist/Bael-0.6.0.zip"
if [[ -e "$ROOT_DIR/dist/Bael.app" && ! -L "$ROOT_DIR/dist/Bael.app" ]]; then echo 'dist/Bael.app existe como carpeta. No se sustituye.' >&2; exit 1; fi
ln -sfn "$BUNDLE" "$ROOT_DIR/dist/Bael.app"
trap - EXIT
if [[ "$MODE" == --build-only ]]; then echo "Paquete local: $ROOT_DIR/dist/Bael-0.6.0.zip"; exit 0; fi
/usr/bin/pkill -x Bael >/dev/null 2>&1 || true
if [[ "$MODE" == --debug ]]; then /usr/bin/lldb -- "$BUNDLE/Contents/MacOS/Bael"; exit; fi
if [[ "${BAEL_UI_FIXTURE:-0}" == 1 ]]; then /usr/bin/open -n "$BUNDLE" --args --ui-fixture; else /usr/bin/open -n "$BUNDLE"; fi
case "$MODE" in
--verify) sleep 2; /usr/bin/pgrep -x Bael >/dev/null; echo 'Bael está en ejecución.';;
--logs|--telemetry) /usr/bin/log stream --info --style compact --predicate 'process == "Bael"';;
esac
