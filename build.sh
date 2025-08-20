#!/bin/bash

# NetSpeedMonitor Build Script
# This script builds the NetSpeedMonitor app for distribution

set -e

PROJECT_NAME="NetSpeedMonitor"
SCHEME_NAME="NetSpeedMonitor"
BUILD_DIR="./build"
ARCHIVE_PATH="$BUILD_DIR/$PROJECT_NAME.xcarchive"
APP_PATH="$BUILD_DIR/$PROJECT_NAME.app"

echo "🚀 Building NetSpeedMonitor..."

# Clean previous builds
echo "🧹 Cleaning previous builds..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Build for release
echo "🔨 Building release version..."
xcodebuild -project "$PROJECT_NAME.xcodeproj" \
           -scheme "$SCHEME_NAME" \
           -configuration Release \
           -derivedDataPath "$BUILD_DIR/DerivedData" \
           SYMROOT="$BUILD_DIR" \
           build

# Copy the built app
echo "📦 Copying built app..."
cp -R "$BUILD_DIR/Release/$PROJECT_NAME.app" "$APP_PATH"

# Create archive for distribution
echo "📦 Creating archive..."
xcodebuild -project "$PROJECT_NAME.xcodeproj" \
           -scheme "$SCHEME_NAME" \
           -configuration Release \
           -archivePath "$ARCHIVE_PATH" \
           archive

echo "✅ Build completed successfully!"
echo "📍 App location: $APP_PATH"
echo "📍 Archive location: $ARCHIVE_PATH"

# Optional: Create DMG
read -p "📦 Create DMG for distribution? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    DMG_NAME="$PROJECT_NAME-v1.0.dmg"
    echo "📦 Creating DMG: $DMG_NAME"
    
    # Create temporary DMG directory
    DMG_DIR="$BUILD_DIR/dmg"
    mkdir -p "$DMG_DIR"
    cp -R "$APP_PATH" "$DMG_DIR/"
    
    # Create README for DMG
    cat > "$DMG_DIR/README.txt" << EOF
NetSpeedMonitor v1.0

Installation:
1. Drag NetSpeedMonitor.app to your Applications folder
2. Run the app - it will appear in your menu bar
3. Enjoy real-time network speed monitoring!

For auto-start at login:
Copy the included com.kamalayman.netspeedmonitor.plist to ~/Library/LaunchAgents/
Then run: launchctl load ~/Library/LaunchAgents/com.kamalayman.netspeedmonitor.plist

Created by Kamal Ayman
EOF
    
    # Copy launch agent
    cp "com.kamalayman.netspeedmonitor.plist" "$DMG_DIR/"
    
    # Create DMG
    hdiutil create -srcfolder "$DMG_DIR" -volname "$PROJECT_NAME" "$BUILD_DIR/$DMG_NAME"
    echo "✅ DMG created: $BUILD_DIR/$DMG_NAME"
fi

echo "🎉 All done! Ready for distribution."
