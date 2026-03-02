#!/bin/bash
set -euo pipefail

echo "Running ci_post_clone.sh (Flutter iOS build setup)"

REPO_DIR="$(pwd)"
FLUTTER_VERSION_CHANNEL="stable"

echo "Cloning Flutter ($FLUTTER_VERSION_CHANNEL) SDK..."
git clone --depth 1 https://github.com/flutter/flutter.git -b "$FLUTTER_VERSION_CHANNEL" "$REPO_DIR/flutter"

export PATH="$REPO_DIR/flutter/bin:$PATH"

echo "Flutter version:"
flutter --version

echo "Running flutter pub get..."
flutter pub get

echo "Generating iOS pods and Xcode project integration..."
cd ios
pod install

