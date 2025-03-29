#!/usr/bin/env bash
set -exo pipefail  # Combined error handling and debug

# Verify Flutter 3.29+ is used
FLUTTER_MIN="3.29.0"
if ! flutter --version | awk '/Flutter/{if ($2 < "'$FLUTTER_MIN'") exit 1}'; then
  echo "Error: Flutter $FLUTTER_MIN+ required" >&2
  exit 1
fi

# Clean build to prevent legacy artifacts
rm -rf build/web

# Build with explicit CanvasKit optimization
flutter build web \
  -t "lib/config/${MAIN}" \
  --dart-define=FLUTTER_WEB_CANVASKIT_FORCE_CPU_ONLY=true

# Verify WASM exclusion
if grep -qR 'application/wasm\|\.wasm' build/web; then
  echo "WASM contamination detected!" >&2
  exit 1
fi

# Secure asset handling with timestamp versioning
mkdir -p build/web/assets/download
echo "Options +Indexes" > build/web/assets/download/.htaccess

VERSION=$(sed -n 's/version: \(.*\)/\1/p' pubspec.yaml | tr -d "'+")
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
APK_NAME="remember-me-${VERSION}-${TIMESTAMP}.apk"

mv "$BITRISE_APK_PATH" "build/web/assets/download/${APK_NAME}"
sha256sum "build/web/assets/download/${APK_NAME}" > "build/web/assets/download/${APK_NAME}.sha256"

# Deployment with WASM exclusion
rsync -rtz --del --progress \
  --exclude='*.wasm*' \
  build/web/ remem-me@ssh-remem-me.alwaysdata.net:/home/remem-me/${TARGET}/

# Cache refresh with validation
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
  -X POST --basic --user "$DEPLOY_API_KEY:" \
  "https://api.alwaysdata.com/v1/site/${SITE_ID}/restart/")

if [ "$HTTP_STATUS" -ne 200 ]; then
  echo "Restart failed with status: $HTTP_STATUS" >&2
  exit 1
fi
