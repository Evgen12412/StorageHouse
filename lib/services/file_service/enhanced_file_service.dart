import 'package:kladovka/services/rust_service/rust_backend.dart';
import 'package:kladovka/services/file_service/Folder_picker.dart';

class EnhancedFileService {
  static bool _rustAvailable = false;
  
  static Future<void> initialize() async {
    _rustAvailable = await RustBackend.isAvailable();
    print('Rust бэкенд доступен: $_rustAvailable');
  }

  /// Анализирует содержимое папки с использованием Rust бэкенда
  static Future<FolderAnalysis?> analyzeFolder(String path) async {
    if (!_rustAvailable) {
      print('Rust бэкенд недоступен, используем базовую функциональность');
      return null;
    }

    try {
      return await RustBackend.analyzeFolder(path);
    } catch (e) {
      print('Ошибка анализа папки: $e');
      return null;
    }
  }

  /// Ищет файлы в папке
  static Future<SearchResult?> searchFiles(String path, String query, {bool searchContent = false}) async {
    if (!_rustAvailable) {
      print('Rust бэкенд недоступен');
      return null;
    }

    try {
      return await RustBackend.searchFiles(path, query, searchContent);
    } catch (e) {
      print('Ошибка поиска файлов: $e');
      return null;
    }
  }

  /// Получает информацию о дисковом пространстве
  static Future<Map<String, dynamic>?> getDiskInfo(String path) async {
    if (!_rustAvailable) {
      print('Rust бэкенд недоступен');
      return null;
    }

    try {
      return await RustBackend.getDiskInfo(path);
    } catch (e) {
      print('Ошибка получения информации о диске: $e');
      return null;
    }
  }

  /// Выбирает папку и анализирует её содержимое
  static Future<Map<String, dynamic>?> pickAndAnalyzeFolder() async {
    try {
      // Используем существующий FolderPicker
      final folderPath = await FolderPicker.pickFolder();
      
      if (folderPath == null) {
        return null;
      }

      // Анализируем папку с помощью Rust
      final analysis = await analyzeFolder(folderPath);
      
      if (analysis == null) {
        return {
          'path': folderPath,
          'name': folderPath.split(RegExp(r'[\\/]')).last,
          'error': 'Не удалось проанализировать папку',
        };
      }

      return {
        'path': folderPath,
        'name': folderPath.split(RegExp(r'[\\/]')).last,
        'analysis': analysis,
        'totalFiles': analysis.totalFiles,
        'totalDirs': analysis.totalDirs,
        'totalSize': analysis.totalSize,
        'files': analysis.files,
      };
    } catch (e) {
      print('Ошибка при выборе и анализе папки: $e');
      return {
        'error': 'Произошла ошибка: $e',
      };
    }
  }

  /// Форматирует размер файла в читаемый вид
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Проверяет доступность Rust бэкенда
  static bool get isRustAvailable => _rustAvailable;
}
