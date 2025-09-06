import 'dart:ffi';
import 'dart:convert';

// Импорты для FFI
import 'package:ffi/ffi.dart';
import 'rust_backend_loader.dart';

// Модели данных
class FileInfo {
  final String path;
  final String name;
  final int size;
  final bool isDir;
  final String modified;

  FileInfo({
    required this.path,
    required this.name,
    required this.size,
    required this.isDir,
    required this.modified,
  });

  factory FileInfo.fromJson(Map<String, dynamic> json) {
    return FileInfo(
      path: json['path'] ?? '',
      name: json['name'] ?? '',
      size: json['size'] ?? 0,
      isDir: json['is_dir'] ?? false,
      modified: json['modified'] ?? '',
    );
  }
}

class FolderAnalysis {
  final int totalFiles;
  final int totalDirs;
  final int totalSize;
  final List<FileInfo> files;

  FolderAnalysis({
    required this.totalFiles,
    required this.totalDirs,
    required this.totalSize,
    required this.files,
  });

  factory FolderAnalysis.fromJson(Map<String, dynamic> json) {
    return FolderAnalysis(
      totalFiles: json['total_files'] ?? 0,
      totalDirs: json['total_dirs'] ?? 0,
      totalSize: json['total_size'] ?? 0,
      files: (json['files'] as List<dynamic>?)
          ?.map((f) => FileInfo.fromJson(f))
          .toList() ?? [],
    );
  }
}

class SearchResult {
  final String query;
  final List<FileInfo> results;
  final int totalFound;

  SearchResult({
    required this.query,
    required this.results,
    required this.totalFound,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      query: json['query'] ?? '',
      results: (json['results'] as List<dynamic>?)
          ?.map((f) => FileInfo.fromJson(f))
          .toList() ?? [],
      totalFound: json['total_found'] ?? 0,
    );
  }
}

// FFI определения
typedef AnalyzeFolderNative = Pointer<Utf8> Function(Pointer<Utf8> path);
typedef AnalyzeFolderDart = Pointer<Utf8> Function(Pointer<Utf8> path);

typedef SearchFilesNative = Pointer<Utf8> Function(
    Pointer<Utf8> path, Pointer<Utf8> query, Int32 searchContent);
typedef SearchFilesDart = Pointer<Utf8> Function(
    Pointer<Utf8> path, Pointer<Utf8> query, int searchContent);

typedef GetDiskInfoNative = Pointer<Utf8> Function(Pointer<Utf8> path);
typedef GetDiskInfoDart = Pointer<Utf8> Function(Pointer<Utf8> path);

typedef FreeCStringNative = Void Function(Pointer<Utf8> s);
typedef FreeCStringDart = void Function(Pointer<Utf8> s);

class RustBackend {
  static DynamicLibrary? _lib;
  static late AnalyzeFolderDart _analyzeFolder;
  static late SearchFilesDart _searchFiles;
  static late GetDiskInfoDart _getDiskInfo;
  static late FreeCStringDart _freeCString;

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Используем новый асинхронный загрузчик библиотек
      _lib = await RustBackendLoader.loadLibrary();
      
      if (_lib == null) {
        throw Exception('Не удалось загрузить Rust библиотеку');
      }

      // Получаем функции из библиотеки
      _analyzeFolder = _lib!
          .lookup<NativeFunction<AnalyzeFolderNative>>('analyze_folder_ffi')
          .asFunction();
      _searchFiles = _lib!
          .lookup<NativeFunction<SearchFilesNative>>('search_files_ffi')
          .asFunction();
      _getDiskInfo = _lib!
          .lookup<NativeFunction<GetDiskInfoNative>>('get_disk_info_ffi')
          .asFunction();
      _freeCString = _lib!
          .lookup<NativeFunction<FreeCStringNative>>('free_c_string')
          .asFunction();

      _initialized = true;
    } catch (e) {
      throw Exception('Не удалось инициализировать Rust бэкенд: $e');
    }
  }

  static Future<FolderAnalysis> analyzeFolder(String path) async {
    await initialize();
    
    final pathPtr = path.toNativeUtf8();
    try {
      final resultPtr = _analyzeFolder(pathPtr);
      final result = resultPtr.toDartString();
      
      // Освобождаем память
      _freeCString(resultPtr);
      
      final json = jsonDecode(result);
      if (json['error'] != null) {
        throw Exception(json['error']);
      }
      
      return FolderAnalysis.fromJson(json);
    } finally {
      calloc.free(pathPtr);
    }
  }

  static Future<SearchResult> searchFiles(
      String path, String query, bool searchContent) async {
    await initialize();
    
    final pathPtr = path.toNativeUtf8();
    final queryPtr = query.toNativeUtf8();
    try {
      final resultPtr = _searchFiles(pathPtr, queryPtr, searchContent ? 1 : 0);
      final result = resultPtr.toDartString();
      
      // Освобождаем память
      _freeCString(resultPtr);
      
      final json = jsonDecode(result);
      if (json['error'] != null) {
        throw Exception(json['error']);
      }
      
      return SearchResult.fromJson(json);
    } finally {
      calloc.free(pathPtr);
      calloc.free(queryPtr);
    }
  }

  static Future<Map<String, dynamic>> getDiskInfo(String path) async {
    await initialize();
    
    final pathPtr = path.toNativeUtf8();
    try {
      final resultPtr = _getDiskInfo(pathPtr);
      final result = resultPtr.toDartString();
      
      // Освобождаем память
      _freeCString(resultPtr);
      
      final json = jsonDecode(result);
      if (json['error'] != null) {
        throw Exception(json['error']);
      }
      
      return json;
    } finally {
      calloc.free(pathPtr);
    }
  }

  // Вспомогательный метод для проверки доступности Rust бэкенда
  static Future<bool> isAvailable() async {
    try {
      await initialize();
      return true;
    } catch (e) {
      print('Rust бэкенд недоступен: $e');
      return false;
    }
  }
}
