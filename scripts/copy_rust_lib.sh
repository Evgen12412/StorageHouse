#!/bin/bash

# Script to copy Rust library to macOS app bundle
# This script should be run as a build phase in Xcode

set -e

RUST_LIB_PATH="${SRCROOT}/rust_backend/target/release/libkladovka_backend.dylib"
FRAMEWORKS_DIR="${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/Contents/Frameworks"
MACOS_DIR="${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/Contents/MacOS"

echo "Copying Rust library to app bundle..."
echo "Source: ${RUST_LIB_PATH}"
echo "Frameworks: ${FRAMEWORKS_DIR}"
echo "MacOS: ${MACOS_DIR}"

# Check if the Rust library exists
if [ ! -f "${RUST_LIB_PATH}" ]; then
    echo "Error: Rust library not found at ${RUST_LIB_PATH}"
    echo "Please build the Rust backend first: cd rust_backend && cargo build --release"
    exit 1
fi

# Create directories if they don't exist
mkdir -p "${FRAMEWORKS_DIR}"
mkdir -p "${MACOS_DIR}"

# Copy library to both locations
cp "${RUST_LIB_PATH}" "${FRAMEWORKS_DIR}/"
cp "${RUST_LIB_PATH}" "${MACOS_DIR}/"

echo "✅ Rust library copied successfully"