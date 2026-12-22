#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MACOSX_DEPLOYMENT_TARGET=13.0
version=$(sed -n 's/^const version = "\(.*\)"$/\1/p' account.go)
arch=${1:-$(uname -m)}
case "$arch" in
    x86_64) export GOARCH=amd64 ;;
    arm64) export GOARCH=arm64 ;;
    *) exit 2 ;;
esac
out="$PWD/../.local/installers/$version"
stage=$(mktemp -d /tmp/gcp-build.XXXXXXXX)
app="$stage/image/GCP-Drive.app"
bin="$app/Contents/MacOS"
res="$app/Contents/Resources"
mkdir -p "$bin" "$res" "$out" "$stage/AppIcon.iconset"
CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o "$bin/gcp-drive-core" .
swiftc -parse-as-library -target "$arch-apple-macosx13.0" -O macos/Drive.swift -o "$bin/GCP-Drive"
if [ "$arch" = "$(uname -m)" ]; then test "$("$bin/gcp-drive-core" version)" = "GCP-Drive $version"; fi
for size in 16 32 128 256 512; do
    sips -z "$size" "$size" ../assets/icon.png --out "$stage/AppIcon.iconset/icon_${size}x${size}.png" >/dev/null
    sips -z "$((size*2))" "$((size*2))" ../assets/icon.png --out "$stage/AppIcon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$stage/AppIcon.iconset" -o "$res/AppIcon.icns"
cp ../LICENSE ../THIRD_PARTY_NOTICES.md "$res/"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>GCP-Drive</string>
<key>CFBundleIdentifier</key><string>com.gestaoculturalpro.gcpdrive</string>
<key>CFBundleExecutable</key><string>GCP-Drive</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleVersion</key><string>$version</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHumanReadableCopyright</key><string>Bruno Albertini | Gestão Cultural Pro</string>
</dict></plist>
PLIST
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - "$bin/gcp-drive-core"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
ln -s /Applications "$stage/image/Applications"
dmg="$out/GCP-Drive-$version-$arch.dmg"
hdiutil create -ov -format UDZO -volname GCP-Drive -srcfolder "$stage/image" "$dmg"
hdiutil verify "$dmg"
if [ "$arch" != "$(uname -m)" ]; then
    lipo -verify_arch "$arch" "$bin/GCP-Drive"
    lipo -verify_arch "$arch" "$bin/gcp-drive-core"
    exit 0
fi
hdiutil attach -readonly -nobrowse -mountpoint "$stage/mnt" "$dmg"
trap 'hdiutil detach "$stage/mnt" || true' EXIT
export HOME="$stage/profile" GCP_DRIVE_STATE="$stage/state"
mkdir -p "$HOME" "$GCP_DRIVE_STATE"
python3 - "$stage/mnt/GCP-Drive.app/Contents/MacOS/GCP-Drive" <<'PY'
import subprocess, sys
with subprocess.Popen([sys.argv[1], "--smoke-test"]) as panel:
    try:
        result = panel.wait(timeout=35)
    except subprocess.TimeoutExpired:
        print("Tempo excedido ao abrir o painel", flush=True)
        panel.kill()
        raise
    if result:
        raise SystemExit(result)
PY
shasum -a 256 "$dmg"
