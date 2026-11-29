#!/usr/bin/env bash
# Vercel build step: fetch a pinned Flutter SDK, then dependencies.
set -euo pipefail
FLUTTER_VERSION=3.38.10
if [ ! -x flutter/bin/flutter ]; then
  curl -sSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" | tar -xJ
fi
git config --global --add safe.directory '*' || true
flutter/bin/flutter config --no-analytics >/dev/null
flutter/bin/flutter pub get
