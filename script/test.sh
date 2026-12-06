#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
SWIFT_DIR="$(dirname "$(xcrun --find swift)")"
PLUGIN="$SWIFT_DIR/../lib/swift/host/plugins/testing/libTestingMacros.dylib"
ARGS=()
if [[ -f "$PLUGIN" ]]; then ARGS=(-Xswiftc -load-plugin-library -Xswiftc "$PLUGIN"); fi
SDK_PATH="${BAEL_SDK:-/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk}"
if [[ ! -d "$SDK_PATH" ]]; then SDK_PATH="$(xcrun --show-sdk-path)"; fi
export SDKROOT="$SDK_PATH"
SCRATCH_PATH="${BAEL_SCRATCH_PATH:-$PWD/.build}"
swift test --scratch-path "$SCRATCH_PATH" --sdk "$SDK_PATH" --disable-sandbox "${ARGS[@]}" "$@"
