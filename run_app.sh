#!/bin/bash

# Build and Run Apple Foundation Model App Script
# This script opens Xcode and runs the app on the default simulator

PROJECT_PATH="/Users/sachinkumar/Desktop/applefoundationmodel"
PROJECT_FILE="$PROJECT_PATH/applefoundationmodel.xcodeproj"
SCHEME="applefoundationmodel"
BUNDLE_ID="in.sachinserver.applefoundationmodel"

echo "🚀 Starting Apple Foundation Model App..."
echo "📁 Project: $PROJECT_FILE"
echo ""

# Step 1: Open Xcode
echo "1️⃣  Opening Xcode..."
open "$PROJECT_FILE"

# Get the default simulator UDID
echo "2️⃣  Finding simulator..."
SIMULATOR_UDID=$(xcrun simctl list devices available | grep -i "iphone" | grep -v "unavailable" | head -1 | sed 's/.*([A-F0-9-]*).*/\1/' | tr -d '()' | awk '{print $NF}')

if [ -z "$SIMULATOR_UDID" ]; then
    echo "❌ No iPhone simulator found!"
    xcrun simctl list devices
    exit 1
fi

echo "📱 Simulator: $SIMULATOR_UDID"

# Shutdown and boot simulator
echo "3️⃣  Preparing simulator..."
xcrun simctl shutdown all 2>/dev/null
sleep 2
xcrun simctl boot "$SIMULATOR_UDID"
sleep 5

# Build
echo "4️⃣  Building project..."
xcodebuild -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -destination "id=$SIMULATOR_UDID" \
    -configuration Debug \
    build

if [ $? -ne 0 ]; then
    echo "❌ Build failed!"
    exit 1
fi

# Install and launch
echo "5️⃣  Installing and launching app..."
xcrun simctl install "$SIMULATOR_UDID" "$PROJECT_PATH/build/Debug-iphonesimulator/$SCHEME.app" 2>/dev/null || true
xcrun simctl launch "$SIMULATOR_UDID" "$BUNDLE_ID"

echo ""
echo "✅ App launched successfully!"
