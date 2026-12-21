#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SOURCES_DIR="$PROJECT_DIR/Sources"
DIST_DIR="$PROJECT_DIR/dist"
APP_NAME="ChatGPT Plus Native"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
APP_BINARY="$APP_BUNDLE/Contents/MacOS/ChatGPTPlusNative"
VERIFY_BINARY="$DIST_DIR/verify-native-client"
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

mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources" "$DIST_DIR"

swiftc \
  -parse-as-library \
  -swift-version 5 \
  -O \
  -framework AppKit \
  -framework AVFoundation \
  -framework Combine \
  -framework Speech \
  -framework UniformTypeIdentifiers \
  -framework UserNotifications \
  -framework WebKit \
  -o "$APP_BINARY" \
  "$SOURCES_DIR/Core/CodexModels.swift" \
  "$SOURCES_DIR/Core/UnreadThreadTracker.swift" \
  "$SOURCES_DIR/Core/CodexRPCClient.swift" \
  "$SOURCES_DIR/App/SIWCSupport.swift" \
  "$SOURCES_DIR/App/SIWCOAuthSupport.swift" \
  "$SOURCES_DIR/App/SIWCAuthManager.swift" \
  "$SOURCES_DIR/App/LocalPreviewSupport.swift" \
  "$SOURCES_DIR/App/SessionArchiveSupport.swift" \
  "$SOURCES_DIR/App/DictationController.swift" \
  "$SOURCES_DIR/App/ChatGPTWebSession.swift" \
  "$SOURCES_DIR/App/ChatGPTRouteOverlay.swift" \
  "$SOURCES_DIR/App/ChatGPTNativeRouteClient.swift" \
  "$SOURCES_DIR/App/DotClient.swift" \
  "$SOURCES_DIR/App/InlineVisualization.swift" \
  "$SOURCES_DIR/App/CapabilitySyncService.swift" \
  "$SOURCES_DIR/App/TaskNotificationManager.swift" \
  "$SOURCES_DIR/App/AppModel.swift" \
  "$SOURCES_DIR/App/WebUIView.swift" \
  "$SOURCES_DIR/App/CCSwitchUIAutomation.swift" \
  "$SOURCES_DIR/App/OAuthBridgeManager.swift" \
  "$SOURCES_DIR/App/OAuthBridgeCLI.swift" \
  "$SOURCES_DIR/App/main.swift"

cp "$PROJECT_DIR/Info.plist" "$APP_BUNDLE/Contents/Info.plist"
mkdir -p "$APP_BUNDLE/Contents/Resources/WebUI"
cp -R "$PROJECT_DIR/Resources/WebUI/." "$APP_BUNDLE/Contents/Resources/WebUI/"
if [ ! -x "$PROJECT_DIR/Resources/ChatGPTKeychainHelper" ]; then
  bash "$PROJECT_DIR/scripts/build-keychain-helper.sh"
fi
cp "$PROJECT_DIR/Resources/ChatGPTKeychainHelper" "$APP_BUNDLE/Contents/Resources/ChatGPTKeychainHelper"
chmod 755 "$APP_BUNDLE/Contents/Resources/ChatGPTKeychainHelper"
HELPER_EXPECTED_CDHASH=$(codesign -dv --verbose=4 "$PROJECT_DIR/Resources/ChatGPTKeychainHelper" 2>&1 | sed -n 's/^CDHash=//p')

ICON_SOURCE="$PROJECT_DIR/AppIcon.icns"
if [ ! -f "$ICON_SOURCE" ] && [ -f "$PROJECT_DIR/../ChatGPT-Plus/AppIcon.icns" ]; then
  ICON_SOURCE="$PROJECT_DIR/../ChatGPT-Plus/AppIcon.icns"
fi
if [ -f "$ICON_SOURCE" ]; then
  cp "$ICON_SOURCE" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
fi

if [ -e "${APP_BINARY}.cstemp" ]; then
  unlink "${APP_BINARY}.cstemp"
fi
/usr/bin/codesign --remove-signature "$APP_BUNDLE" >/dev/null 2>&1 || true

"$RCODESIGN" sign \
  --pem-file "$SIGNING_KEY" \
  --pem-file "$SIGNING_CERT" \
  --timestamp-url none \
  "$APP_BUNDLE" >/dev/null
codesign --verify --deep --strict --verbose=2 "$APP_BUNDLE"
HELPER_ACTUAL_CDHASH=$(codesign -dv --verbose=4 "$APP_BUNDLE/Contents/Resources/ChatGPTKeychainHelper" 2>&1 | sed -n 's/^CDHash=//p')
if [ "$HELPER_EXPECTED_CDHASH" != "$HELPER_ACTUAL_CDHASH" ]; then
  printf 'Stable Keychain helper signature changed: expected %s, got %s\n' "$HELPER_EXPECTED_CDHASH" "$HELPER_ACTUAL_CDHASH" >&2
  exit 1
fi

if [ "${SKIP_VERIFIER:-0}" != "1" ]; then
  swiftc \
    -parse-as-library \
    -swift-version 5 \
    -O \
    -o "$VERIFY_BINARY" \
    "$SOURCES_DIR/Core/CodexModels.swift" \
    "$SOURCES_DIR/Core/CodexRPCClient.swift" \
    "$SOURCES_DIR/CLI/VerifyMain.swift"
fi

printf 'Built app: %s\n' "$APP_BUNDLE"
if [ "${SKIP_VERIFIER:-0}" != "1" ]; then
  printf 'Built verifier: %s\n' "$VERIFY_BINARY"
fi
