#!/bin/bash

# Development run script that copies the library and runs Flutter

set -e

echo "🦀 Building Rust backend..."
cd rust_backend
cargo build --release
cd ..

echo "📦 Copying library for development..."
cp rust_backend/target/release/libkladovka_backend.dylib .

echo "📱 Running Flutter app..."
flutter run -d macos