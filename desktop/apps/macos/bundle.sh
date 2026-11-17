#!/bin/sh
# Builds the island and wraps it in Island.app, so Spotlight and Launchpad
# can open it. Usage: apps/macos/bundle.sh [folder], /Applications by default.
set -eu

cd "$(dirname "$0")/../.."
dest="${1:-/Applications}"
app="$dest/Island.app"
version=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)

cargo build --release -p island-macos

rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp target/release/island "$app/Contents/MacOS/island"
# LSUIElement: no Dock icon, also before the app sets its own policy.
cat > "$app/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Island</string>
    <key>CFBundleIdentifier</key><string>com.thealejandro.island</string>
    <key>CFBundleExecutable</key><string>island</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$version</string>
    <key>CFBundleVersion</key><string>$version</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
EOF
# Ad hoc: Apple Silicon runs nothing unsigned.
codesign --force --sign - "$app"
echo "$app"
