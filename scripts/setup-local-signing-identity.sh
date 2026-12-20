#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SIGNING_DIR="$PROJECT_DIR/signing"
KEY_FILE="$SIGNING_DIR/local-signing-key.pem"
CERT_FILE="$SIGNING_DIR/local-signing-cert.pem"
CERT_NAME="ChatGPT Plus Local Signing"

if [ -s "$KEY_FILE" ] && [ -s "$CERT_FILE" ]; then
  printf 'Local signing identity already exists: %s\n' "$SIGNING_DIR"
  exit 0
fi

mkdir -p "$SIGNING_DIR"
chmod 700 "$SIGNING_DIR"
umask 077

openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout "$KEY_FILE" \
  -out "$CERT_FILE" \
  -days 3650 \
  -subj "/CN=$CERT_NAME" \
  -addext "keyUsage=critical,digitalSignature" \
  -addext "extendedKeyUsage=codeSigning" \
  -addext "basicConstraints=critical,CA:TRUE" >/dev/null 2>&1

chmod 600 "$KEY_FILE"
chmod 644 "$CERT_FILE"
printf 'Created local signing identity in: %s\n' "$SIGNING_DIR"
