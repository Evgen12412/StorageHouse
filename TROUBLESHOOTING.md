# Устранение неполадок

## Проблема: "Rust бэкенд недоступен"

### ✅ Решение (пошагово):

1. **Убедитесь, что Rust библиотека собрана:**
   ```bash
   cd rust_backend
   cargo build --release
   ```

2. **Скопируйте библиотеку в правильное место:**
   ```bash
   cd ..
   ./scripts/copy_libs.sh
   ```

3. **Проверьте, что библиотека скопирована:**
   ```bash
   ls -la native_libs/
   ```
   Должен появиться файл `libkladovka_backend.dylib` (для macOS)

4. **Очистите кэш Flutter:**
   ```bash
   flutter clean
   flutter pub get
   ```

5. **Запустите приложение:**
   ```bash
   flutter run -d macos
   ```

### 🔍 Диагностика:

**Проверьте логи в консоли:**
- Должно появиться: `✅ Загружаем Rust библиотеку из: /path/to/libkladovka_backend.dylib`
- Должно появиться: `Rust бэкенд доступен: true`

**Если библиотека не найдена:**
- Проверьте, что файл существует: `find . -name "*.dylib"`
- Убедитесь, что вы находитесь в корневой директории проекта
- Проверьте права доступа к файлу: `chmod +x native_libs/libkladovka_backend.dylib`

### 🧪 Тестирование:

Запустите тесты для проверки:
```bash
flutter test test/app_integration_test.dart
```

Должно появиться:
```
✅ Rust бэкенд успешно загружен и готов к работе
All tests passed!
```

### 📱 Проверка в приложении:

1. Запустите приложение
2. В верхней части экрана должен появиться зеленый индикатор: "Rust бэкенд активен"
3. При выборе папки должна появиться детальная статистика

### 🤖 Для Android:

**Дополнительные шаги для Android:**
```bash
# Соберите библиотеку для Android
cd rust_backend
cargo build --release --target aarch64-linux-android

# Скопируйте в правильные места
cd ..
./scripts/copy_libs.sh

# Запустите на Android
flutter run -d emulator-5554
```

**Проверка Android библиотеки:**
```bash
ls -la android/app/src/main/jniLibs/arm64-v8a/
```
Должен появиться файл `libkladovka_backend.so`

### 🚨 Если проблема остается:

1. **Пересоберите всё с нуля:**
   ```bash
   cd rust_backend
   cargo clean
   cargo build --release
   cd ..
   rm -rf native_libs
   mkdir native_libs
   cp rust_backend/target/release/libkladovka_backend.dylib native_libs/
   flutter clean
   flutter pub get
   ```

2. **Проверьте версии:**
   ```bash
   rustc --version
   flutter --version
   ```

3. **Запустите диагностический тест:**
   ```bash
   flutter test test/library_loading_test.dart
   ```

### 💡 Полезные команды:

- `flutter doctor` - проверка настроек Flutter
- `cargo check` - проверка Rust кода
- `flutter analyze` - анализ Dart кода
- `ls -la native_libs/` - проверка наличия библиотек

### 📞 Если ничего не помогает:

1. Убедитесь, что используете macOS (другие платформы требуют дополнительной настройки)
2. Проверьте, что у вас установлен Rust: `rustc --version`
3. Убедитесь, что у вас установлен Flutter: `flutter --version`
4. Попробуйте запустить в режиме debug: `flutter run --debug`
