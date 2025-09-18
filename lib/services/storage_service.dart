/// Flutter service for interfacing with Rust backend via FFI
/// Provides high-level API for storage management functionality

import 'dart:ffi';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:ffi/ffi.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import '../models/storage_models.dart';

/// Type definitions for FFI functions
typedef InitializeBackendNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef InitializeBackendDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef GetStorageListNative = Pointer<Utf8> Function(Int32, Int32);
typedef GetStorageListDart = Pointer<Utf8> Function(int, int);

typedef GetStorageStatsNative = Pointer<Utf8> Function();
typedef GetStorageStatsDart = Pointer<Utf8> Function();

typedef CreateStorageNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef CreateStorageDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef GetStorageByIdNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef GetStorageByIdDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef UpdateStorageNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef UpdateStorageDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef SearchStoragesNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef SearchStoragesDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef CreateStorageBoxNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef CreateStorageBoxDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef UpdateStorageBoxNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef UpdateStorageBoxDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef DeleteStorageBoxNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef DeleteStorageBoxDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef GetStorageBoxByIdNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef GetStorageBoxByIdDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef SearchStorageBoxesNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef SearchStorageBoxesDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef FreeCStringNative = Void Function(Pointer<Utf8>);
typedef FreeCStringDart = void Function(Pointer<Utf8>);

typedef CleanupBackendNative = Pointer<Utf8> Function();
typedef CleanupBackendDart = Pointer<Utf8> Function();

// Добавляем новые типы для работы с предметами
typedef GetItemsByBoxNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef GetItemsByBoxDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef CreateItemNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef CreateItemDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef DeleteItemNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef DeleteItemDart = Pointer<Utf8> Function(Pointer<Utf8>);

// Добавляем типы для работы с удалением хранилищ
typedef DeleteStorageNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef DeleteStorageDart = Pointer<Utf8> Function(Pointer<Utf8>);

/// Service for storage management with Rust backend integration
class StorageService {
  static StorageService? _instance;
  static DynamicLibrary? _library;
  
  // FFI function references for storage operations
  InitializeBackendDart? _initializeBackend;
  GetStorageListDart? _getStorageList;
  GetStorageStatsDart? _getStorageStats;
  CreateStorageDart? _createStorage;
  GetStorageByIdDart? _getStorageById;
  UpdateStorageDart? _updateStorage;
  SearchStoragesDart? _searchStorages;
  FreeCStringDart? _freeCString;
  CleanupBackendDart? _cleanupBackend;
  DeleteStorageDart? _deleteStorage; // Добавляем ссылку на функцию удаления хранилищ
  
  // FFI function references for box operations
  CreateStorageBoxDart? _createStorageBox;
  UpdateStorageBoxDart? _updateStorageBox;
  DeleteStorageBoxDart? _deleteStorageBox;
  GetStorageBoxByIdDart? _getStorageBoxById;
  SearchStorageBoxesDart? _searchStorageBoxes;
  
  // Добавляем FFI function references для работы с предметами
  GetItemsByBoxDart? _getItemsByBox;
  CreateItemDart? _createItem;
  DeleteItemDart? _deleteItem;
  
  bool _isInitialized = false;
  bool _isInitializing = false; // Add flag to prevent multiple initializations
  
  /// Private constructor for singleton pattern
  StorageService._();
  
  /// Gets singleton instance
  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }
  
  /// Initializes the service and loads Rust library
  Future<bool> initialize() async {
    // If already initialized, return true immediately
    if (_isInitialized) {
      return true;
    }
    
    // If already initializing, wait for it to complete
    if (_isInitializing) {
      // Wait a bit and then check again
      await Future.delayed(Duration(milliseconds: 100));
      return _isInitialized;
    }
    
    _isInitializing = true;
    
    try {
      // Determine the correct library path based on platform
      String libraryPath;
      String assetPath;
      if (Platform.isAndroid) {
        libraryPath = 'lib/native_libs/arm64-v8a/libkladovka_backend.so';
        assetPath = 'assets/lib/native_libs/arm64-v8a/libkladovka_backend.so';
      } else if (Platform.isIOS) {
        libraryPath = 'lib/native_libs/aarch64-apple-ios/libkladovka_backend.dylib';
        assetPath = 'assets/lib/native_libs/aarch64-apple-ios/libkladovka_backend.dylib';
      } else if (Platform.isMacOS) {
        libraryPath = 'lib/native_libs/aarch64-apple-darwin/libkladovka_backend.dylib';
        assetPath = 'assets/lib/native_libs/aarch64-apple-darwin/libkladovka_backend.dylib';
      } else {
        throw Exception('Unsupported platform');
      }
      
      // Get the app directory and construct full path
      final appDir = await getApplicationDocumentsDirectory();
      final fullPath = '${appDir.path}/$libraryPath';
      
      // Try to load the library directly from the file first
      try {
        _library = DynamicLibrary.open(fullPath);
      } catch (e) {
        // Try to copy from assets if it doesn't exist
        try {
          await _copyLibraryFromAssets(assetPath, fullPath);
          _library = DynamicLibrary.open(fullPath);
        } catch (e2) {
          // Try to load using process library as fallback
          try {
            _library = DynamicLibrary.process();
          } catch (e3) {
            _isInitializing = false;
            return false;
          }
        }
      }
      
      // Bind FFI functions
      try {
        _initializeBackend = _library!
            .lookup<NativeFunction<InitializeBackendNative>>('initialize_backend')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _getStorageList = _library!
            .lookup<NativeFunction<GetStorageListNative>>('get_storage_list')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _getStorageStats = _library!
            .lookup<NativeFunction<GetStorageStatsNative>>('get_storage_stats')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _createStorage = _library!
            .lookup<NativeFunction<CreateStorageNative>>('create_storage')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _getStorageById = _library!
            .lookup<NativeFunction<GetStorageByIdNative>>('get_storage_by_id')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _updateStorage = _library!
            .lookup<NativeFunction<UpdateStorageNative>>('update_storage')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _searchStorages = _library!
            .lookup<NativeFunction<SearchStoragesNative>>('search_storages')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _deleteStorage = _library!
            .lookup<NativeFunction<DeleteStorageNative>>('delete_storage')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _freeCString = _library!
            .lookup<NativeFunction<FreeCStringNative>>('free_c_string')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _cleanupBackend = _library!
            .lookup<NativeFunction<CleanupBackendNative>>('cleanup_backend')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      // Box operations
      try {
        _createStorageBox = _library!
            .lookup<NativeFunction<CreateStorageBoxNative>>('create_storage_box')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _updateStorageBox = _library!
            .lookup<NativeFunction<UpdateStorageBoxNative>>('update_storage_box')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _deleteStorageBox = _library!
            .lookup<NativeFunction<DeleteStorageBoxNative>>('delete_storage_box')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _getStorageBoxById = _library!
            .lookup<NativeFunction<GetStorageBoxByIdNative>>('get_storage_box_by_id')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _searchStorageBoxes = _library!
            .lookup<NativeFunction<SearchStorageBoxesNative>>('search_storage_boxes')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      // Item operations
      try {
        _getItemsByBox = _library!
            .lookup<NativeFunction<GetItemsByBoxNative>>('get_items_by_box')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _createItem = _library!
            .lookup<NativeFunction<CreateItemNative>>('create_item')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }
      
      try {
        _deleteItem = _library!
            .lookup<NativeFunction<DeleteItemNative>>('delete_item')
            .asFunction();
      } catch (e) {
        _isInitializing = false;
        rethrow;
      }

      // Initialize backend with database
      final dbPath = '${appDir.path}/storage.db';
      final pathPtr = dbPath.toNativeUtf8();
      
      // Check if _initializeBackend is not null before calling it
      if (_initializeBackend == null) {
        malloc.free(pathPtr);
        _isInitializing = false;
        return false;
      }
      
      try {
        final resultPtr = _initializeBackend!(pathPtr);
        final resultStr = resultPtr.toDartString();
        _freeCString!(resultPtr);
        
        final json = jsonDecode(resultStr) as Map<String, dynamic>;
        
        if (json.containsKey('error')) {
          malloc.free(pathPtr);
          _isInitializing = false;
          return false;
        }
        
        malloc.free(pathPtr);
        _isInitialized = true;
        _isInitializing = false;
        return true;
      } catch (e) {
        malloc.free(pathPtr);
        _isInitializing = false;
        return false;
      }
    } catch (e) {
      _isInitializing = false;
      return false;
    }
  }
  
  /// Copies library from assets to app directory
  Future<void> _copyLibraryFromAssets(String assetPath, String destinationPath) async {
    print('📥 Copying library from assets: $assetPath -> $destinationPath');
    
    try {
      // Create directory if it doesn't exist
      final file = File(destinationPath);
      await file.create(recursive: true);
      
      // Copy file from assets
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await file.writeAsBytes(bytes);
      
      print('✅ Library copied successfully');
    } catch (e) {
      print('❌ Failed to copy library: $e');
      rethrow;
    }
  }
  
  /// Resets the service state (for testing or recovery)
  void reset() {
    _isInitialized = false;
    _isInitializing = false;
    _instance = null;
  }
  
  /// Checks if the service is initialized and backend is available
  bool get isAvailable => _isInitialized;
  
  /// Cleans up resources
  Future<void> cleanup() async {
    if (_isInitialized) {
      try {
        final resultPtr = _cleanupBackend!();
        final resultStr = resultPtr.toDartString();
        _freeCString!(resultPtr);
        print('Backend cleanup: $resultStr');
      } catch (e) {
        print('Cleanup error: $e');
      }
      _isInitialized = false;
    }
  }
  
  /// Deletes a storage box by ID
  Future<ApiResponse<bool>> deleteStorageBox(String boxId) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final boxIdPtr = boxId.toNativeUtf8();
      
      final resultPtr = _deleteStorageBox!(boxIdPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(boxIdPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final success = json['success'] ?? false;
      return ApiResponse.success(success);
    } catch (e) {
      return ApiResponse.error('Failed to delete storage box: $e');
    }
  }
  
  /// Deletes a storage by ID
  Future<ApiResponse<bool>> deleteStorage(String storageId) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final storageIdPtr = storageId.toNativeUtf8();
      
      final resultPtr = _deleteStorage!(storageIdPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(storageIdPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final success = json['success'] ?? false;
      return ApiResponse.success(success);
    } catch (e) {
      return ApiResponse.error('Failed to delete storage: $e');
    }
  }
  
  /// Gets a storage by its ID
  Future<ApiResponse<Storage>> getStorageById(String storageId) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final storageIdPtr = storageId.toNativeUtf8();
      
      final resultPtr = _getStorageById!(storageIdPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(storageIdPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final storage = Storage.fromJson(json);
      return ApiResponse.success(storage);
    } catch (e) {
      return ApiResponse.error('Failed to get storage: $e');
    }
  }
  
  /// Updates an existing storage
  Future<ApiResponse<Storage>> updateStorage(UpdateStorageRequest request) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final requestJson = jsonEncode(request.toJson());
      final requestPtr = requestJson.toNativeUtf8();
      
      final resultPtr = _updateStorage!(requestPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(requestPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final storage = Storage.fromJson(json);
      return ApiResponse.success(storage);
    } catch (e) {
      return ApiResponse.error('Failed to update storage: $e');
    }
  }
  
  /// Searches for storages by name
  Future<ApiResponse<List<Storage>>> searchStorages(SearchRequest request) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final requestJson = jsonEncode(request.toJson());
      final requestPtr = requestJson.toNativeUtf8();
      
      final resultPtr = _searchStorages!(requestPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(requestPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      // Check if the response has the expected structure
      if (!json.containsKey('results')) {
        return ApiResponse.error('Invalid response format: missing results key');
      }
      
      final storagesJson = json['results'] as List<dynamic>;
      final storages = storagesJson
          .map((s) => Storage.fromJson(s as Map<String, dynamic>))
          .toList();
      
      return ApiResponse.success(storages);
    } catch (e, stack) {
      print('Error in searchStorages: $e\nStack trace: $stack');
      return ApiResponse.error('Failed to search storages: $e');
    }
  }
  
  /// Gets a storage box by its ID
  Future<ApiResponse<StorageBox>> getStorageBoxById(String boxId) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final boxIdPtr = boxId.toNativeUtf8();
      
      final resultPtr = _getStorageBoxById!(boxIdPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(boxIdPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final storageBox = StorageBox.fromJson(json);
      return ApiResponse.success(storageBox);
    } catch (e) {
      return ApiResponse.error('Failed to get storage box: $e');
    }
  }
  
  /// Gets list of all storages with pagination
  Future<ApiResponse<List<Storage>>> getStorageList({
    int limit = 100,
    int offset = 0,
  }) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      // Convert Flutter pagination (limit, offset) to Rust pagination (page, page_size)
      final pageSize = limit;
      final page = offset ~/ limit; // Calculate page number from offset
      
      final resultPtr = _getStorageList!(page, pageSize);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      // Check if the response has the expected structure
      if (!json.containsKey('storages')) {
        return ApiResponse.error('Invalid response format: missing storages key');
      }
      
      final storagesJson = json['storages'] as List<dynamic>;
      final storages = storagesJson
          .map((s) => Storage.fromJson(s as Map<String, dynamic>))
          .toList();
      
      return ApiResponse.success(storages);
    } catch (e) {
      return ApiResponse.error('Failed to get storage list: $e');
    }
  }
  
  /// Gets storage statistics
  Future<ApiResponse<StorageStats>> getStorageStats() async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final resultPtr = _getStorageStats!();
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final stats = StorageStats.fromJson(json);
      return ApiResponse.success(stats);
    } catch (e) {
      return ApiResponse.error('Failed to get storage stats: $e');
    }
  }
  
  /// Gets storage entries with nested boxes and items for UI display
  Future<ApiResponse<List<Entry>>> getStorageEntries() async {
    print('Getting storage entries...');
    final storagesResponse = await getStorageList();
    print('Storage list response: ${storagesResponse.success}, count: ${storagesResponse.data?.length}');

    if (!storagesResponse.success) {
      return ApiResponse.error(storagesResponse.error!);
    }

    final storages = storagesResponse.data!;
    final entries = <Entry>[];
    
    print('Processing ${storages.length} storages...');

    // Convert each storage to Entry format with real box data
    for (final storage in storages) {
      print('Processing storage: ${storage.name}, ID: ${storage.id}, boxes: ${storage.boxesCount}');
      // Fetch real boxes for this storage
      final boxesResponse = await getBoxesByStorage(storage.id);
      print('Boxes response for ${storage.name}: ${boxesResponse.success}, count: ${boxesResponse.data?.length}');
      List<Entry> boxEntries = [];

      if (boxesResponse.success && boxesResponse.data != null) {
        // Convert StorageBox objects to Entry objects
        for (final box in boxesResponse.data!) {
          print('Processing box: ${box.name}, ID: ${box.id}, items: ${box.itemsCount}');
          // Fetch items for this box
          final itemsResponse = await getItemsByBox(box.id);
          print('Items response for ${box.name}: ${itemsResponse.success}, count: ${itemsResponse.data?.length}');
          List<Entry> itemEntries = [];

          if (itemsResponse.success && itemsResponse.data != null) {
            // Convert Item objects to Entry objects
            itemEntries = itemsResponse.data!.map((item) {
              print('Processing item: ${item.name}, ID: ${item.id}');
              return Entry(
                id: item.id,
                title: item.name,
                description: item.description,
                type: 'item',
                createdAt: item.createdAt,
                itemCount: 1,
                fillPercentage: 0.0,
                children: [],
              );
            }).toList();
          }

          // Create Entry for box with its items
          final boxEntry = Entry(
            id: box.id,
            title: box.name,
            description: box.description,
            type: 'box',
            createdAt: box.createdAt,
            itemCount: box.itemsCount,
            fillPercentage: box.fillPercentage,
            children: itemEntries,
          );

          boxEntries.add(boxEntry);
        }
      }

      // Create Entry for storage with its boxes
      final storageEntry = Entry(
        id: storage.id,
        title: storage.name,
        description: storage.description,
        type: 'storage',
        createdAt: storage.createdAt,
        itemCount: storage.boxesCount,
        fillPercentage: storage.fillPercentage,
        children: boxEntries,
      );
      
      print('Created storage entry: ${storageEntry.title}, ID: ${storageEntry.id}, children: ${storageEntry.children.length}');
      entries.add(storageEntry);
    }
    
    print('Returning ${entries.length} entries');
    return ApiResponse.success(entries);
  }
  
  /// Gets storage boxes for a specific storage
  Future<ApiResponse<List<StorageBox>>> getBoxesByStorage(String storageId) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final storageIdPtr = storageId.toNativeUtf8();
      
      // Call the FFI function get_boxes_by_storage
      final resultPtr = _library!
          .lookup<NativeFunction<Pointer<Utf8> Function(Pointer<Utf8>)>>('get_boxes_by_storage')
          .asFunction<Pointer<Utf8> Function(Pointer<Utf8>)>()(storageIdPtr);
      
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(storageIdPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final boxesJson = json['boxes'] as List<dynamic>;
      final boxes = boxesJson
          .map((b) => StorageBox.fromJson(b as Map<String, dynamic>))
          .toList();
      
      return ApiResponse.success(boxes);
    } catch (e) {
      return ApiResponse.error('Failed to get boxes by storage: $e');
    }
  }
  
  /// Gets items for a specific box
  Future<ApiResponse<List<Item>>> getItemsByBox(String boxId) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final boxIdPtr = boxId.toNativeUtf8();
      
      final resultPtr = _getItemsByBox!(boxIdPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(boxIdPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final itemsJson = json['items'] as List<dynamic>;
      final items = itemsJson
          .map((i) => Item.fromJson(i as Map<String, dynamic>))
          .toList();
      
      return ApiResponse.success(items);
    } catch (e) {
      return ApiResponse.error('Failed to get items by box: $e');
    }
  }
  
  /// Creates a new storage
  Future<ApiResponse<Storage>> createStorage(CreateStorageRequest request) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final requestJson = jsonEncode(request.toJson());
      final requestPtr = requestJson.toNativeUtf8();
      
      final resultPtr = _createStorage!(requestPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(requestPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final storage = Storage.fromJson(json);
      return ApiResponse.success(storage);
    } catch (e) {
      return ApiResponse.error('Failed to create storage: $e');
    }
  }
  
  /// Creates a new storage box
  Future<ApiResponse<StorageBox>> createStorageBox(CreateStorageBoxRequest request) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final requestJson = jsonEncode(request.toJson());
      final requestPtr = requestJson.toNativeUtf8();
      
      final resultPtr = _createStorageBox!(requestPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(requestPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final storageBox = StorageBox.fromJson(json);
      return ApiResponse.success(storageBox);
    } catch (e) {
      return ApiResponse.error('Failed to create storage box: $e');
    }
  }
  
  /// Creates a new item in a box
  Future<ApiResponse<Item>> createItem(Map<String, dynamic> itemData) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final requestJson = jsonEncode(itemData);
      final requestPtr = requestJson.toNativeUtf8();
      
      final resultPtr = _createItem!(requestPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(requestPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final item = Item.fromJson(json);
      return ApiResponse.success(item);
    } catch (e) {
      return ApiResponse.error('Failed to create item: $e');
    }
  }
  
  /// Deletes an item by ID
  Future<ApiResponse<bool>> deleteItem(String itemId) async {
    if (!_isInitialized) {
      return ApiResponse.error('Service not initialized');
    }
    
    try {
      final itemIdPtr = itemId.toNativeUtf8();
      
      final resultPtr = _deleteItem!(itemIdPtr);
      final resultStr = resultPtr.toDartString();
      _freeCString!(resultPtr);
      malloc.free(itemIdPtr);
      
      final json = jsonDecode(resultStr) as Map<String, dynamic>;
      
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error']);
      }
      
      final success = json['success'] ?? false;
      return ApiResponse.success(success);
    } catch (e) {
      return ApiResponse.error('Failed to delete item: $e');
    }
  }
}