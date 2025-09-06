import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class RustBackendLoader {
  static DynamicLibrary? _cachedLibrary;
  
  static Future<DynamicLibrary?> loadLibrary() async {
    if (_cachedLibrary != null) {
      return _cachedLibrary;
    }
    
    _cachedLibrary = await _loadLibraryAsync();
    return _cachedLibrary;
  }
  
  static DynamicLibrary? _loadLibrary() {
    try {
      // Пути к библиотекам
      final libraryPaths = <String>[];
      
      if (Platform.isMacOS) {
        libraryPaths.addAll([
          'native_libs/libkladovka_backend.dylib',
          'rust_backend/target/release/libkladovka_backend.dylib',
          'rust_backend/target/debug/libkladovka_backend.dylib',
        ]);
      } else if (Platform.isLinux) {
        libraryPaths.addAll([
          'native_libs/libkladovka_backend.so',
          'rust_backend/target/release/libkladovka_backend.so',
        ]);
      } else if (Platform.isWindows) {
        libraryPaths.addAll([
          'native_libs/kladovka_backend.dll',
          'rust_backend/target/release/kladovka_backend.dll',
        ]);
      } else if (Platform.isAndroid) {
        libraryPaths.addAll([
          'libkladovka_backend.so', // Android автоматически ищет в jniLibs
          'native_libs/libkladovka_backend_android_arm64.so',
        ]);
      } else if (Platform.isIOS) {
        // Для iOS нужно использовать статическую библиотеку
        libraryPaths.addAll([
          'native_libs/libkladovka_backend.a',
          'rust_backend/target/release/libkladovka_backend.a',
        ]);
      }

      // Пробуем загрузить библиотеку из каждого пути
      for (final libPath in libraryPaths) {
        try {
          // Пробуем разные базовые пути
          final possibleRoots = [
            Directory.current.path,
            path.dirname(Directory.current.path),
            path.join(Directory.current.path, '..'),
            path.join(Directory.current.path, '..', '..'),
          ];
          
          for (final root in possibleRoots) {
            final fullPath = path.join(root, libPath);
            
            print('Проверяем путь: $fullPath');
            
            if (File(fullPath).existsSync()) {
              print('✅ Загружаем Rust библиотеку из: $fullPath');
              return DynamicLibrary.open(fullPath);
            } else {
              print('❌ Файл не найден: $fullPath');
            }
          }
        } catch (e) {
          print('❌ Не удалось загрузить $libPath: $e');
          continue;
        }
      }

      // Если не нашли в файловой системе, пробуем системную загрузку
      if (Platform.isMacOS) {
        return DynamicLibrary.open('libkladovka_backend.dylib');
      } else if (Platform.isLinux) {
        return DynamicLibrary.open('libkladovka_backend.so');
      } else if (Platform.isWindows) {
        return DynamicLibrary.open('kladovka_backend.dll');
      } else if (Platform.isAndroid) {
        return DynamicLibrary.open('libkladovka_backend.so');
      }

      return null;
    } catch (e) {
      print('Ошибка загрузки Rust библиотеки: $e');
      return null;
    }
  }

  static DynamicLibrary? get library => _loadLibrary();
  
  static Future<DynamicLibrary?> _loadLibraryAsync() async {
    try {
      // Сначала пробуем загрузить из файловой системы
      final fileSystemLibrary = _loadLibrary();
      if (fileSystemLibrary != null) {
        return fileSystemLibrary;
      }
      
      // Если не найдено в файловой системе, пробуем загрузить из assets
      if (Platform.isMacOS) {
        return await _loadFromAssets('native_libs/libkladovka_backend.dylib');
      } else if (Platform.isLinux) {
        return await _loadFromAssets('native_libs/libkladovka_backend.so');
      } else if (Platform.isWindows) {
        return await _loadFromAssets('native_libs/kladovka_backend.dll');
      } else if (Platform.isAndroid) {
        // Для Android пробуем системную загрузку (из jniLibs)
        try {
          return DynamicLibrary.open('libkladovka_backend.so');
        } catch (e) {
          print('Системная загрузка не удалась, пробуем из assets: $e');
          return await _loadFromAssets('native_libs/libkladovka_backend_android_arm64.so');
        }
      }
      
      return null;
    } catch (e) {
      print('Ошибка асинхронной загрузки Rust библиотеки: $e');
      return null;
    }
  }
  
  static Future<DynamicLibrary?> _loadFromAssets(String assetPath) async {
    try {
      print('Пробуем загрузить библиотеку из assets: $assetPath');
      
      // Загружаем библиотеку из assets
      final ByteData data = await rootBundle.load(assetPath);
      
      // Создаем временный файл
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(path.join(tempDir.path, path.basename(assetPath)));
      
      // Записываем данные в временный файл
      await tempFile.writeAsBytes(data.buffer.asUint8List());
      
      print('✅ Создан временный файл: ${tempFile.path}');
      
      // Загружаем библиотеку из временного файла
      return DynamicLibrary.open(tempFile.path);
    } catch (e) {
      print('❌ Не удалось загрузить из assets: $e');
      return null;
    }
  }
}
