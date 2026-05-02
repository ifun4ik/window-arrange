#!/bin/bash

# Exit on error
set -e

echo "🚀 Building Window Arrange (Release)..."

# 1. Build the products
swift build -c release --product window-arrange-ui
swift build -c release --product window-arrange

# 2. Define paths
UI_BINARY=".build/arm64-apple-macosx/release/window-arrange-ui"
CLI_BINARY=".build/arm64-apple-macosx/release/window-arrange"
APP_NAME="WindowArrange.app"
DEST_DIR="$APP_NAME/Contents/MacOS"

# 3. Create app bundle structure if it doesn't exist
mkdir -p "$DEST_DIR"
mkdir -p "$APP_NAME/Contents/Resources"

# Generate Info.plist
echo "📝 Generating Info.plist..."
cat > "$APP_NAME/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>WindowArrange</string>
    <key>CFBundleIdentifier</key>
    <string>com.alexandroff.WindowArrange</string>
    <key>CFBundleName</key>
    <string>WindowArrange</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
EOF

# 4. Copy binaries and resources into the app bundle
echo "📦 Packaging binaries and resources into $APP_NAME..."
cp "$UI_BINARY" "$DEST_DIR/WindowArrange"
cp "$CLI_BINARY" "$DEST_DIR/window-arrange"

# Copy App Icon (.icns for the bundle)
if [ -f "AppIcon.icns" ]; then
    cp "AppIcon.icns" "$APP_NAME/Contents/Resources/AppIcon.icns"
fi

# Copy SPM Resources (Compiled Assets, SVGs, etc.)
echo "🎨 Packaging UI assets..."
SPM_BUNDLE=".build/arm64-apple-macosx/release/WindowArrange_WindowArrangeUI.bundle"
if [ -d "$SPM_BUNDLE" ]; then
    # Copy the contents of the bundle to Resources
    cp -R "$SPM_BUNDLE/" "$APP_NAME/Contents/Resources/"
fi

# Ensure the AppIcon.icns is also there (some apps use it as a fallback)
if [ -f "AppIcon.icns" ]; then
    cp "AppIcon.icns" "$APP_NAME/Contents/Resources/AppIcon.icns"
fi

# 5. Set permissions
chmod +x "$DEST_DIR/WindowArrange"
chmod +x "$DEST_DIR/window-arrange"

# 6. Move to Applications
echo "🚚 Moving $APP_NAME to /Applications..."
# Remove old version if exists
rm -rf "/Applications/$APP_NAME"
cp -R "$APP_NAME" "/Applications/"

# 7. Ad-hoc sign the application bundle
echo "🔐 Ad-hoc signing the application..."
codesign --force --deep -s - "/Applications/$APP_NAME"

echo "✅ Success! Window Arrange is now in your Applications folder."
echo "   You can run it with: open /Applications/$APP_NAME"
