#!/bin/bash

# Скрипт для сборки Rust библиотеки для всех платформ

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUST_BACKEND_DIR="$PROJECT_ROOT/rust_backend"

echo "🚀 Начинаем сборку Rust библиотеки для всех платформ..."

cd "$RUST_BACKEND_DIR"

# Устанавливаем целевые платформы
echo "📦 Устанавливаем целевые платформы..."
rustup target add x86_64-apple-darwin aarch64-apple-darwin
rustup target add aarch64-linux-android

# Сборка для macOS
echo "🍎 Собираем для macOS..."
cargo build --release --target x86_64-apple-darwin
cargo build --release --target aarch64-apple-darwin

# Сборка для Android
echo "🤖 Собираем для Android..."
cargo build --release --target aarch64-linux-android

echo "✅ Сборка завершена!"

# Копируем библиотеки
echo "📋 Копируем библиотеки..."
cd "$PROJECT_ROOT"
./scripts/copy_libs.sh

echo "🎉 Готово! Теперь можно запускать на любой платформе:"
echo "  macOS: flutter run -d macos"
echo "  Android: flutter run -d emulator-5554"
echo "  iOS: flutter run -d ios"
