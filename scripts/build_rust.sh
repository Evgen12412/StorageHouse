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

# Сборка только для macOS (x86_64 и arm64) - упрощенная версия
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

echo "✅ Сборка завершена!"
echo "📁 Результаты сохранены в: $OUTPUT_DIR"
ls -la "$OUTPUT_DIR"