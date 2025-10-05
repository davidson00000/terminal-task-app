#!/bin/bash
# Script to create an iOS Xcode project from Swift source files

set -e

PROJECT_NAME="EXITONTaskShell"
BUNDLE_ID="com.exiton.taskshell"

echo "Creating Xcode project for $PROJECT_NAME..."

# Use xcodeproj gem if available, otherwise use swift package
if command -v xcodegen &> /dev/null; then
    echo "Using xcodegen..."
    # Create project.yml for xcodegen
    cat > project.yml << EOF
name: $PROJECT_NAME
options:
  bundleIdPrefix: com.exiton
targets:
  $PROJECT_NAME:
    type: application
    platform: iOS
    deploymentTarget: "17.0"
    sources:
      - $PROJECT_NAME
    settings:
      PRODUCT_BUNDLE_IDENTIFIER: $BUNDLE_ID
      SWIFT_VERSION: "6.0"
      ENABLE_PREVIEWS: YES
      DEVELOPMENT_TEAM: ""
      INFOPLIST_KEY_UIApplicationSceneManifest_Generation: YES
      INFOPLIST_KEY_UILaunchScreen_Generation: YES
      INFOPLIST_KEY_UISupportedInterfaceOrientations: "UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight UIInterfaceOrientationPortrait"
      SUPPORTED_PLATFORMS: "iphoneos iphonesimulator"
      SUPPORTS_MACCATALYST: NO
      TARGETED_DEVICE_FAMILY: "1,2"
  ${PROJECT_NAME}Tests:
    type: bundle.unit-test
    platform: iOS
    deploymentTarget: "17.0"
    sources:
      - ${PROJECT_NAME}Tests
    dependencies:
      - target: $PROJECT_NAME
    settings:
      PRODUCT_BUNDLE_IDENTIFIER: ${BUNDLE_ID}.tests
      SWIFT_VERSION: "6.0"
      DEVELOPMENT_TEAM: ""
EOF
    xcodegen generate
else
    echo "xcodegen not found. Please install via: brew install xcodegen"
    echo ""
    echo "Alternative: Open Xcode and create a new project manually:"
    echo "1. File > New > Project"
    echo "2. Choose 'iOS' > 'App'"
    echo "3. Product Name: $PROJECT_NAME"
    echo "4. Interface: SwiftUI"
    echo "5. Storage: None (we'll add SwiftData manually)"
    echo "6. Save to: $(pwd)"
    echo "7. Delete the generated ContentView.swift and ${PROJECT_NAME}App.swift"
    echo "8. Add all files from $PROJECT_NAME/ directory"
    exit 1
fi

echo "✓ Xcode project created successfully!"
echo ""
echo "Next steps:"
echo "  1. open ${PROJECT_NAME}.xcodeproj"
echo "  2. Select your Development Team in Signing & Capabilities"
echo "  3. Build and run (⌘R)"
