#!/bin/bash

# Скрипт для сборки Rust бэкенда для разных платформ

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_BACKEND_DIR="$PROJECT_ROOT/rust_backend"
OUTPUT_DIR="$PROJECT_ROOT/native_libs"

echo "🚀 Начинаем сборку Rust бэкенда..."

# Создаем директорию для выходных файлов
mkdir -p "$OUTPUT_DIR"

cd "$RUST_BACKEND_DIR"

# Сборка для macOS (x86_64 и arm64)
echo "📦 Собираем для macOS..."
cargo build --release --target x86_64-apple-darwin
cargo build --release --target aarch64-apple-darwin

# Копируем библиотеки
cp "target/x86_64-apple-darwin/release/libkladovka_backend.dylib" "$OUTPUT_DIR/libkladovka_backend_x86_64.dylib"
cp "target/aarch64-apple-darwin/release/libkladovka_backend.dylib" "$OUTPUT_DIR/libkladovka_backend_arm64.dylib"

# Создаем универсальную библиотеку для macOS
echo "🔧 Создаем универсальную библиотеку для macOS..."
lipo -create \
    "$OUTPUT_DIR/libkladovka_backend_x86_64.dylib" \
    "$OUTPUT_DIR/libkladovka_backend_arm64.dylib" \
    -output "$OUTPUT_DIR/libkladovka_backend.dylib"

# Сборка для Linux
echo "🐧 Собираем для Linux..."
cargo build --release --target x86_64-unknown-linux-gnu
cp "target/x86_64-unknown-linux-gnu/release/libkladovka_backend.so" "$OUTPUT_DIR/libkladovka_backend.so"

# Сборка для Windows
echo "🪟 Собираем для Windows..."
cargo build --release --target x86_64-pc-windows-gnu
cp "target/x86_64-pc-windows-gnu/release/kladovka_backend.dll" "$OUTPUT_DIR/kladovka_backend.dll"

# Сборка для Android (ARM64)
echo "🤖 Собираем для Android ARM64..."
cargo build --release --target aarch64-linux-android
cp "target/aarch64-linux-android/release/libkladovka_backend.so" "$OUTPUT_DIR/libkladovka_backend_android_arm64.so"

# Копируем заголовочные файлы
cp "target/include/kladovka_backend.h" "$OUTPUT_DIR/"

echo "✅ Сборка завершена!"
echo "📁 Результаты сохранены в: $OUTPUT_DIR"
ls -la "$OUTPUT_DIR"
