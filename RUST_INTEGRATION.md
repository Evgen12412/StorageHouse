# Интеграция Rust бэкенда с Flutter

Этот проект демонстрирует интеграцию Rust бэкенда с Flutter приложением через FFI (Foreign Function Interface).

## Структура проекта

```
kladovka/
├── lib/
│   ├── services/
│   │   ├── rust_service/
│   │   │   ├── rust_backend.dart          # Dart обертки для Rust функций
│   │   │   └── rust_backend_loader.dart   # Загрузчик библиотек
│   │   └── file_service/
│   │       └── enhanced_file_service.dart # Улучшенный сервис файлов
├── rust_backend/                          # Rust библиотека
│   ├── src/
│   │   └── lib.rs                         # Основная логика Rust
│   ├── Cargo.toml                         # Конфигурация Rust
│   └── build.rs                           # Скрипт сборки
└── scripts/
    └── build_rust.sh                      # Скрипт сборки для всех платформ
```

## Возможности Rust бэкенда

- **Анализ папок**: Подсчет файлов, папок и общего размера
- **Поиск файлов**: По имени и содержимому с поддержкой регулярных выражений
- **Информация о диске**: Получение метаданных файлов и папок
- **Высокая производительность**: Многопоточность и эффективная работа с файловой системой

## Установка и сборка

### 1. Установка Rust

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env
```

### 2. Установка целевых платформ

```bash
# Для macOS
rustup target add x86_64-apple-darwin aarch64-apple-darwin

# Для Linux
rustup target add x86_64-unknown-linux-gnu

# Для Windows
rustup target add x86_64-pc-windows-gnu

# Для Android
rustup target add aarch64-linux-android
```

### 3. Сборка Rust библиотеки

```bash
# Автоматическая сборка для всех платформ
./scripts/build_rust.sh

# Или ручная сборка для конкретной платформы
cd rust_backend
cargo build --release
```

### 4. Установка зависимостей Flutter

```bash
flutter pub get
```

## Использование

### Инициализация

```dart
import 'package:kladovka/services/file_service/enhanced_file_service.dart';

// Инициализация сервиса
await EnhancedFileService.initialize();

// Проверка доступности Rust бэкенда
bool isAvailable = EnhancedFileService.isRustAvailable;
```

### Анализ папки

```dart
// Анализ содержимого папки
final analysis = await EnhancedFileService.analyzeFolder('/path/to/folder');

if (analysis != null) {
  print('Файлов: ${analysis.totalFiles}');
  print('Папок: ${analysis.totalDirs}');
  print('Общий размер: ${EnhancedFileService.formatFileSize(analysis.totalSize)}');
}
```

### Поиск файлов

```dart
// Поиск по имени
final searchResult = await EnhancedFileService.searchFiles(
  '/path/to/folder',
  '*.txt',
  searchContent: false,
);

// Поиск по содержимому
final contentSearch = await EnhancedFileService.searchFiles(
  '/path/to/folder',
  'keyword',
  searchContent: true,
);
```

### Выбор и анализ папки

```dart
final result = await EnhancedFileService.pickAndAnalyzeFolder();

if (result != null && result['error'] == null) {
  final analysis = result['analysis'] as FolderAnalysis;
  // Используем результаты анализа
}
```

## Поддерживаемые платформы

- ✅ **macOS** (x86_64, ARM64)
- ✅ **Linux** (x86_64)
- ✅ **Windows** (x86_64)
- ✅ **Android** (ARM64)
- ⚠️ **iOS** (требует дополнительной настройки)

## Структуры данных

### FileInfo
```dart
class FileInfo {
  final String path;      // Полный путь к файлу
  final String name;      // Имя файла
  final int size;         // Размер в байтах
  final bool isDir;       // Является ли папкой
  final String modified;  // Дата изменения
}
```

### FolderAnalysis
```dart
class FolderAnalysis {
  final int totalFiles;        // Общее количество файлов
  final int totalDirs;         // Общее количество папок
  final int totalSize;         // Общий размер в байтах
  final List<FileInfo> files;  // Список всех файлов и папок
}
```

### SearchResult
```dart
class SearchResult {
  final String query;           // Поисковый запрос
  final List<FileInfo> results; // Найденные файлы
  final int totalFound;         // Количество найденных файлов
}
```

## Отладка

### Проверка загрузки библиотеки

```dart
// В консоли должно появиться сообщение о статусе Rust бэкенда
await EnhancedFileService.initialize();
```

### Логи

Все ошибки и предупреждения выводятся в консоль с префиксом:
- `Rust бэкенд доступен: true/false`
- `Ошибка анализа папки: ...`
- `Ошибка поиска файлов: ...`

## Производительность

Rust бэкенд обеспечивает:
- **Быстрый анализ** больших папок с тысячами файлов
- **Эффективный поиск** с поддержкой регулярных выражений
- **Многопоточность** для обработки файловой системы
- **Минимальное потребление памяти** благодаря статической типизации

## Безопасность

- Все операции с файловой системой выполняются через безопасные Rust функции
- Автоматическое управление памятью
- Проверка ошибок на всех уровнях
- Валидация входных данных

## Расширение функциональности

Для добавления новых функций:

1. Добавьте функцию в `rust_backend/src/lib.rs`
2. Создайте FFI обертку с атрибутом `#[no_mangle]`
3. Обновите `cbindgen.toml` для генерации заголовков
4. Добавьте Dart обертку в `rust_backend.dart`
5. Обновите `enhanced_file_service.dart`

## Устранение неполадок

### Библиотека не загружается / "Rust бэкенд недоступен"

**Решение 1: Автоматическое копирование библиотек**
```bash
./scripts/copy_libs.sh
```

**Решение 2: Ручное копирование**
```bash
# Создайте директорию native_libs
mkdir -p native_libs

# Скопируйте библиотеку для вашей платформы
# macOS:
cp rust_backend/target/release/libkladovka_backend.dylib native_libs/

# Linux:
cp rust_backend/target/release/libkladovka_backend.so native_libs/

# Windows:
cp rust_backend/target/release/kladovka_backend.dll native_libs/
```

**Решение 3: Проверка путей**
- Убедитесь, что библиотека собрана для вашей платформы
- Проверьте, что файл существует: `ls -la native_libs/`
- Проверьте логи загрузки в консоли приложения

**Решение 4: Пересборка**
```bash
cd rust_backend
cargo build --release
cd ..
./scripts/copy_libs.sh
flutter clean
flutter pub get
```

### Ошибки компиляции
- Проверьте версии Rust и Flutter
- Убедитесь, что все целевые платформы установлены
- Очистите кэш: `flutter clean && flutter pub get`

### Низкая производительность
- Используйте release сборку: `cargo build --release`
- Проверьте, что используется оптимизированная версия библиотеки
