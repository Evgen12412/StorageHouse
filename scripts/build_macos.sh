#!/bin/bash

# Build script for Rust backend and Flutter app

set -e

echo "🦀 Building Rust backend..."
cd rust_backend
cargo build --release
cd ..

echo "📱 Building Flutter app..."
flutter build macos --release

echo "📦 Copying Rust library to app bundle..."
RUST_LIB="rust_backend/target/release/libkladovka_backend.dylib"
APP_BUNDLE="build/macos/Build/Products/Release/kladovka.app"

if [ -f "$RUST_LIB" ]; then
    cp "$RUST_LIB" "$APP_BUNDLE/Contents/MacOS/"
    cp "$RUST_LIB" "$APP_BUNDLE/Contents/Frameworks/"
    echo "✅ Library copied successfully"
else
    echo "❌ Error: Rust library not found"
    exit 1
fi

echo "🎉 Build completed successfully!"
echo "📱 App location: $APP_BUNDLE"