#!/bin/bash

# Clean Build Script - Removes build artifacts and rebuilds

PROJECT_PATH="/Users/sachinkumar/Desktop/applefoundationmodel"
PROJECT_FILE="$PROJECT_PATH/applefoundationmodel.xcodeproj"
SCHEME="applefoundationmodel"
BUNDLE_ID="in.sachinserver.applefoundationmodel"

echo "🧹 Cleaning build artifacts..."
xcodebuild -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    clean

echo ""
echo "🔨 Fresh build starting..."

# Get the default simulator UDID
SIMULATOR_UDID=$(xcrun simctl list devices available | grep -i "iphone" | grep -v "unavailable" | head -1 | sed 's/.*([A-F0-9-]*).*/\1/' | tr -d '()' | awk '{print $NF}')

if [ -z "$SIMULATOR_UDID" ]; then
    echo "❌ No iPhone simulator found!"
    xcrun simctl list devices
    exit 1
fi

echo "📱 Using simulator: $SIMULATOR_UDID"

# Shutdown and boot simulator
xcrun simctl shutdown all 2>/dev/null
sleep 2
xcrun simctl boot "$SIMULATOR_UDID"
sleep 5

# Build
echo "🔨 Building..."
xcodebuild -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -destination "id=$SIMULATOR_UDID" \
    -configuration Debug \
    build

if [ $? -ne 0 ]; then
    echo "❌ Build failed"
    exit 1
fi

# Install and launch
echo "📦 Installing and launching..."
xcrun simctl install "$SIMULATOR_UDID" "$PROJECT_PATH/build/Debug-iphonesimulator/$SCHEME.app" 2>/dev/null || true
xcrun simctl launch "$SIMULATOR_UDID" "$BUNDLE_ID"

echo "✅ Clean build and run completed!"
