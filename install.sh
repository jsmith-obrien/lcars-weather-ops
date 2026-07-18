#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Weather"
BUNDLE_DIR="$HOME/Desktop/${APP_NAME}.app"
CONTENTS="$BUNDLE_DIR/Contents"

echo "Building Weather widget (release)..."
swift build -c release 2>&1

echo ""
echo "Assembling ${APP_NAME}.app..."
rm -rf "$BUNDLE_DIR"
mkdir -p "$CONTENTS/MacOS"
mkdir -p "$CONTENTS/Resources"

cp .build/release/WeatherWidget "$CONTENTS/MacOS/WeatherWidget"
cp Resources/Info.plist "$CONTENTS/Info.plist"

echo "Installed to: $BUNDLE_DIR"
echo ""
echo "To run:  open \"$BUNDLE_DIR\""
