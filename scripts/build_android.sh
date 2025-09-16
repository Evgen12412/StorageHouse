#!/bin/bash

# Build script for Android with all architectures

set -e

echo "🤖 Building Rust backend for Android..."

# Set up Android NDK environment
export ANDROID_SDK_ROOT="/Users/evgenijs/Library/Android/sdk"
export ANDROID_NDK_ROOT="$ANDROID_SDK_ROOT/ndk/29.0.14033849"
export NDK_HOST_TAG="darwin-x86_64"

# Check if NDK exists
if [ ! -d "$ANDROID_NDK_ROOT" ]; then
    echo "❌ Android NDK not found at $ANDROID_NDK_ROOT"
    echo "Looking for alternative NDK path..."
    export ANDROID_NDK_ROOT="/Volumes/Untitled/Android/ndk/29.0.1313456"
    if [ ! -d "$ANDROID_NDK_ROOT" ]; then
        echo "❌ Android NDK not found at $ANDROID_NDK_ROOT either"
        # Try finding any NDK version
        for ndk_path in "/Users/evgenijs/Library/Android/sdk/ndk"/*; do
            if [ -d "$ndk_path" ]; then
                export ANDROID_NDK_ROOT="$ndk_path"
                echo "✅ Found NDK at: $ANDROID_NDK_ROOT"
                break
            fi
        done
        if [ ! -d "$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG" ]; then
            echo "❌ No valid NDK installation found"
            exit 1
        fi
    fi
fi

echo "✅ Using Android NDK at: $ANDROID_NDK_ROOT"

# Set up cross-compilation environment variables
export PATH="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG/bin:$PATH"

# Set up C/C++ compilers for each target
export CC_aarch64_linux_android="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG/bin/aarch64-linux-android21-clang"
export CC_armv7_linux_androideabi="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG/bin/armv7a-linux-androideabi21-clang"
export CC_i686_linux_android="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG/bin/i686-linux-android21-clang"
export CC_x86_64_linux_android="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG/bin/x86_64-linux-android21-clang"

cd rust_backend

# Install Android targets if not already installed
echo "📲 Installing Rust Android targets..."
rustup target add aarch64-linux-android armv7-linux-androideabi i686-linux-android x86_64-linux-android

# Build function for each architecture
build_for_android() {
    local target=$1
    local cc_var=$2
    local arch_name=$3
    
    echo "📱 Building for $arch_name ($target)..."
    
    # Clean environment to avoid conflicts
    unset CC CXX AR CFLAGS CXXFLAGS RUSTFLAGS
    unset CC_aarch64_apple_darwin
    unset CC_x86_64_apple_darwin
    
    # Set target-specific environment
    export CC="$cc_var"
    export AR="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG/bin/llvm-ar"
    
    # Set the correct target for cargo
    export CARGO_BUILD_TARGET="$target"
    
    # Set CC for the specific target
    local target_env=$(echo $target | tr '-' '_')
    export CC_$target_env="$cc_var"
    export AR_$target_env="$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/$NDK_HOST_TAG/bin/llvm-ar"
    
    # Ensure we're targeting Android, not macOS
    export CFLAGS="-DANDROID=1"
    export CXXFLAGS="-DANDROID=1"
    
    # Build for this specific target
    cargo build --target $target --release
}

# Build for all Android architectures
build_for_android "aarch64-linux-android" "$CC_aarch64_linux_android" "arm64-v8a"
build_for_android "armv7-linux-androideabi" "$CC_armv7_linux_androideabi" "armeabi-v7a"
build_for_android "i686-linux-android" "$CC_i686_linux_android" "x86"
build_for_android "x86_64-linux-android" "$CC_x86_64_linux_android" "x86_64"

cd ..

echo "📦 Copying Android libraries to jniLibs..."

# Create directories if they don't exist
mkdir -p android/app/src/main/jniLibs/arm64-v8a
mkdir -p android/app/src/main/jniLibs/armeabi-v7a
mkdir -p android/app/src/main/jniLibs/x86
mkdir -p android/app/src/main/jniLibs/x86_64

# Copy libraries to correct Android directories
cp rust_backend/target/aarch64-linux-android/release/libkladovka_backend.so android/app/src/main/jniLibs/arm64-v8a/
cp rust_backend/target/armv7-linux-androideabi/release/libkladovka_backend.so android/app/src/main/jniLibs/armeabi-v7a/
cp rust_backend/target/i686-linux-android/release/libkladovka_backend.so android/app/src/main/jniLibs/x86/
cp rust_backend/target/x86_64-linux-android/release/libkladovka_backend.so android/app/src/main/jniLibs/x86_64/

echo "📱 Building Flutter Android app..."
flutter build apk --debug

echo "🎉 Android build completed successfully!"
echo "📱 APK location: build/app/outputs/flutter-apk/app-debug.apk"