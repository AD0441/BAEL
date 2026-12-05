#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
GENERATOR="$(mktemp -d /private/tmp/bael-brand.XXXXXX)"
trap 'rm -rf "$GENERATOR"' EXIT
xcrun swiftc Sources/BaelCore/MarkGeometry.swift script/make_brand.swift -o "$GENERATOR/make-brand"
"$GENERATOR/make-brand"
/usr/bin/iconutil -c icns Resources/AppIcon.iconset -o Resources/AppIcon.icns
