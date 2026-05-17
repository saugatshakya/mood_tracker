#!/bin/bash
set -e

FLUTTER_VERSION="3.22.3"
FLUTTER_CACHE="/vercel/cache/flutter"

if [ -d "$FLUTTER_CACHE" ]; then
  echo "Using cached Flutter SDK..."
  cp -r "$FLUTTER_CACHE" /tmp/flutter
else
  echo "Downloading Flutter SDK $FLUTTER_VERSION..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1 /tmp/flutter
  mkdir -p "$FLUTTER_CACHE"
  cp -r /tmp/flutter/* "$FLUTTER_CACHE/"
fi

export PATH="/tmp/flutter/bin:$PATH"
flutter config --enable-web --no-analytics
flutter build web
