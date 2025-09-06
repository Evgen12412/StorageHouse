#!/bin/bash

# Скрипт для копирования Rust библиотек в native_libs

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_BACKEND_DIR="$PROJECT_ROOT/rust_backend"
NATIVE_LIBS_DIR="$PROJECT_ROOT/native_libs"

echo "📦 Копируем Rust библиотеки..."

# Создаем директорию native_libs
mkdir -p "$NATIVE_LIBS_DIR"

# Копируем библиотеки для macOS
if [ -f "$RUST_BACKEND_DIR/target/release/libkladovka_backend.dylib" ]; then
    cp "$RUST_BACKEND_DIR/target/release/libkladovka_backend.dylib" "$NATIVE_LIBS_DIR/"
    echo "✅ Скопирована macOS библиотека"
else
    echo "⚠️  macOS библиотека не найдена"
fi

# Копируем библиотеки для Linux
if [ -f "$RUST_BACKEND_DIR/target/release/libkladovka_backend.so" ]; then
    cp "$RUST_BACKEND_DIR/target/release/libkladovka_backend.so" "$NATIVE_LIBS_DIR/"
    echo "✅ Скопирована Linux библиотека"
else
    echo "⚠️  Linux библиотека не найдена"
fi

# Копируем библиотеки для Windows
if [ -f "$RUST_BACKEND_DIR/target/release/kladovka_backend.dll" ]; then
    cp "$RUST_BACKEND_DIR/target/release/kladovka_backend.dll" "$NATIVE_LIBS_DIR/"
    echo "✅ Скопирована Windows библиотека"
else
    echo "⚠️  Windows библиотека не найдена"
fi

# Копируем библиотеки для Android
if [ -f "$RUST_BACKEND_DIR/target/aarch64-linux-android/release/libkladovka_backend.so" ]; then
    cp "$RUST_BACKEND_DIR/target/aarch64-linux-android/release/libkladovka_backend.so" "$NATIVE_LIBS_DIR/libkladovka_backend_android_arm64.so"
    
    # Создаем директорию для Android jniLibs
    mkdir -p "$PROJECT_ROOT/android/app/src/main/jniLibs/arm64-v8a"
    cp "$RUST_BACKEND_DIR/target/aarch64-linux-android/release/libkladovka_backend.so" "$PROJECT_ROOT/android/app/src/main/jniLibs/arm64-v8a/libkladovka_backend.so"
    
    echo "✅ Скопирована Android библиотека"
else
    echo "⚠️  Android библиотека не найдена"
fi

echo "🎉 Копирование завершено!"
echo "📁 Библиотеки находятся в: $NATIVE_LIBS_DIR"
ls -la "$NATIVE_LIBS_DIR"
