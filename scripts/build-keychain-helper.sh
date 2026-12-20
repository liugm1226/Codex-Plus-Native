#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUTPUT="$PROJECT_DIR/Resources/ChatGPTKeychainHelper"
RCODESIGN="${RCODESIGN:-$PROJECT_DIR/tools/rcodesign}"
SIGNING_DIR="$PROJECT_DIR/signing"
SIGNING_KEY="$SIGNING_DIR/local-signing-key.pem"
SIGNING_CERT="$SIGNING_DIR/local-signing-cert.pem"

if [ ! -x "$RCODESIGN" ]; then
  if command -v rcodesign >/dev/null 2>&1; then
    RCODESIGN="$(command -v rcodesign)"
  else
    printf 'Missing signing tool: %s\nInstall rcodesign and set RCODESIGN=/path/to/rcodesign.\n' "$RCODESIGN" >&2
    exit 1
  fi
fi
if [ ! -s "$SIGNING_KEY" ] || [ ! -s "$SIGNING_CERT" ]; then
  bash "$PROJECT_DIR/scripts/setup-local-signing-identity.sh"
fi

mkdir -p "$PROJECT_DIR/Resources"
swiftc \
  -swift-version 5 \
  -O \
  -framework Security \
  -o "$OUTPUT" \
  "$PROJECT_DIR/Sources/KeychainHelper/main.swift"
chmod 755 "$OUTPUT"
"$RCODESIGN" sign \
  --pem-file "$PROJECT_DIR/signing/local-signing-key.pem" \
  --pem-file "$PROJECT_DIR/signing/local-signing-cert.pem" \
  --timestamp-url none \
  "$OUTPUT" >/dev/null
codesign --verify --strict --verbose=2 "$OUTPUT"
printf 'Built stable Keychain helper: %s\n' "$OUTPUT"
