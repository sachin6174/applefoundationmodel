#!/bin/bash

# macOS Build and Run Script

PROJECT_PATH="/Users/sachinkumar/Desktop/applefoundationmodel"
PROJECT_FILE="$PROJECT_PATH/applefoundationmodel.xcodeproj"
SCHEME="applefoundationmodel"

echo "🚀 Building for macOS..."

# Build
xcodebuild -project "$PROJECT_FILE" \
    -scheme "$SCHEME" \
    -configuration Debug \
    build

if [ $? -ne 0 ]; then
    echo "❌ Build failed"
    exit 1
fi

# Find and run the built app - look in DerivedData
APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData -name "$SCHEME.app" -type d 2>/dev/null | grep -v "Index.noindex" | head -1)

if [ -z "$APP_PATH" ]; then
    # Try the local build directory
    APP_PATH="$PROJECT_PATH/build/Debug/applefoundationmodel.app"
fi

if [ -d "$APP_PATH" ]; then
    echo "✅ Build successful!"
    echo "🚀 Launching: $APP_PATH"
    # Terminate any running instances of the app to ensure the new version is launched
    killall "$SCHEME" 2>/dev/null || true
    sleep 0.5
    open "$APP_PATH"
    echo "✅ App launched!"
else
    echo "❌ App bundle not found"
    echo "Searched at: $APP_PATH"
    exit 1
fi
