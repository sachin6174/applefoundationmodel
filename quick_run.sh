#!/bin/bash

# Quick Run Script - Just builds and runs (no Xcode window)
# Faster if you already have Xcode open or just want to run the app

PROJECT_PATH="/Users/sachinkumar/Desktop/applefoundationmodel"
PROJECT_FILE="$PROJECT_PATH/applefoundationmodel.xcodeproj"
SCHEME="applefoundationmodel"
BUNDLE_ID="in.sachinserver.applefoundationmodel"

echo "🚀 Quick Build & Run..."

# Get the default simulator UDID - find the first available iPhone simulator
SIMULATOR_UDID=$(xcrun simctl list devices available | grep -i "iphone" | grep -v "unavailable" | head -1 | sed 's/.*(\([A-F0-9-]*\)).*/\1/')

if [ -z "$SIMULATOR_UDID" ]; then
    echo "❌ No iPhone simulator found!"
    echo "Available simulators:"
    xcrun simctl list devices
    exit 1
fi

echo "📱 Simulator UDID: $SIMULATOR_UDID"

# Shutdown any running simulators
echo "⏹️  Shutting down any running simulators..."
xcrun simctl shutdown all 2>/dev/null

# Wait a moment
sleep 2

# Boot simulator
echo "🔌 Booting simulator..."
xcrun simctl boot "$SIMULATOR_UDID"

# Wait for simulator to fully boot
echo "⏳ Waiting for simulator to fully boot..."
sleep 5

# Build the app
echo "🔨 Building app..."
xcodebuild -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -destination "id=$SIMULATOR_UDID" \
    -configuration Debug \
    build

if [ $? -ne 0 ]; then
    echo "❌ Build failed"
    exit 1
fi

# Install and launch the app
echo "📦 Installing and launching app..."
xcrun simctl install "$SIMULATOR_UDID" "$PROJECT_PATH/build/Debug-iphonesimulator/$SCHEME.app" 2>/dev/null || true

# Launch the app
xcrun simctl launch "$SIMULATOR_UDID" "$BUNDLE_ID"

if [ $? -eq 0 ]; then
    echo "✅ App launched!"
else
    echo "❌ Failed to launch app"
    exit 1
fi
