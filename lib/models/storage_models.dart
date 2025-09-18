/// Flutter models for storage system
/// These models correspond to the Rust backend DTOs and entities

import 'dart:convert';

/// Storage entity model
class Storage {
  final String id;
  final String name;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int boxesCount;
  final int totalItemsCount;
  final double fillPercentage;

  const Storage({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.boxesCount,
    required this.totalItemsCount,
    required this.fillPercentage,
  });

  /// Creates Storage from JSON
  factory Storage.fromJson(Map<String, dynamic> json) {
    return Storage(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      boxesCount: json['boxes_count'] as int,
      totalItemsCount: json['total_items_count'] as int,
      fillPercentage: (json['fill_percentage'] as num).toDouble(),
    );
  }

  /// Creates an empty Storage instance
  factory Storage.empty() {
    return Storage(
      id: '',
      name: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      boxesCount: 0,
      totalItemsCount: 0,
      fillPercentage: 0.0,
    );
  }

  /// Converts Storage to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'boxes_count': boxesCount,
      'total_items_count': totalItemsCount,
      'fill_percentage': fillPercentage,
    };
  }

  @override
  String toString() {
    return 'Storage(id: $id, name: $name, boxes: $boxesCount, items: $totalItemsCount)';
  }
}

/// Storage box entity model  
class StorageBox {
  final String id;
  final String storageId;
  final String name;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int itemsCount;
  final double fillPercentage;
  final int? maxCapacity;
  final String? imagePath;

  const StorageBox({
    required this.id,
    required this.storageId,
    required this.name,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.itemsCount,
    required this.fillPercentage,
    this.maxCapacity,
    this.imagePath,
  });

  factory StorageBox.fromJson(Map<String, dynamic> json) {
    return StorageBox(
      id: json['id'] as String,
      storageId: json['storage_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      itemsCount: json['items_count'] as int,
      fillPercentage: (json['fill_percentage'] as num).toDouble(),
      maxCapacity: json['max_capacity'] as int?,
      imagePath: json['image_path'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'storage_id': storageId,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'items_count': itemsCount,
      'fill_percentage': fillPercentage,
      'max_capacity': maxCapacity,
      'image_path': imagePath,
    };
  }
}

/// Item entity model
class Item {
  final String id;
  final String boxId;
  final String name;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? imagePath;
  final Map<String, dynamic>? metadata;

  const Item({
    required this.id,
    required this.boxId,
    required this.name,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    this.imagePath,
    this.metadata,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as String,
      boxId: json['box_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      imagePath: json['image_path'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'box_id': boxId,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'image_path': imagePath,
      'metadata': metadata,
    };
  }
}

/// DTO for creating new storage
class CreateStorageRequest {
  final String name;
  final String? description;

  const CreateStorageRequest({
    required this.name,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
    };
  }
}

/// DTO for creating new storage box
class CreateStorageBoxRequest {
  final String storageId;
  final String name;
  final String? description;
  final String? imagePath;
  final int? maxCapacity;

  const CreateStorageBoxRequest({
    required this.storageId,
    required this.name,
    this.description,
    this.imagePath,
    this.maxCapacity,
  });

  Map<String, dynamic> toJson() {
    return {
      'storage_id': storageId,
      'name': name,
      'description': description,
      'image_path': imagePath,
      'max_capacity': maxCapacity,
    };
  }
}

/// DTO for updating storage box
class UpdateStorageBoxRequest {
  final String id;
  final String name;
  final String? description;
  final String? imagePath;
  final int? maxCapacity;

  const UpdateStorageBoxRequest({
    required this.id,
    required this.name,
    this.description,
    this.imagePath,
    this.maxCapacity,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_path': imagePath,
      'max_capacity': maxCapacity,
    };
  }
}

/// DTO for updating storage
class UpdateStorageRequest {
  final String? name;
  final String? description;

  const UpdateStorageRequest({
    this.name,
    this.description,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (name != null) json['name'] = name;
    if (description != null) json['description'] = description;
    return json;
  }
}

/// DTO for searching storage boxes
class SearchBoxRequest {
  final String query;
  final String? storageId;
  final int? limit;

  const SearchBoxRequest({
    required this.query,
    this.storageId,
    this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'storage_id': storageId,
      'limit': limit,
    };
  }
}

/// DTO for searching storages
class SearchRequest {
  final String query;
  final int? limit;

  const SearchRequest({
    required this.query,
    this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'limit': limit,
    };
  }
}

/// DTO for search results
class SearchResponse {
  final String query;
  final List<Storage> results;
  final int totalFound;

  const SearchResponse({
    required this.query,
    required this.results,
    required this.totalFound,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    return SearchResponse(
      query: json['query'] as String,
      results: (json['results'] as List<dynamic>)
          .map((s) => Storage.fromJson(s as Map<String, dynamic>))
          .toList(),
      totalFound: json['total_found'] as int,
    );
  }
}

/// Storage statistics for dashboard
class StorageStats {
  final int totalStorages;
  final int totalBoxes;
  final int totalItems;
  final double averageFillPercentage;

  const StorageStats({
    required this.totalStorages,
    required this.totalBoxes,
    required this.totalItems,
    required this.averageFillPercentage,
  });

  factory StorageStats.fromJson(Map<String, dynamic> json) {
    return StorageStats(
      totalStorages: json['total_storages'] as int,
      totalBoxes: json['total_boxes'] as int,
      totalItems: json['total_items'] as int,
      averageFillPercentage: (json['average_fill_percentage'] as num).toDouble(),
    );
  }

  /// Formatted free space percentage
  String get freeSpacePercentage {
    final freeSpace = 100.0 - averageFillPercentage;
    return '${freeSpace.toStringAsFixed(0)}%';
  }
}

/// Response wrapper for API calls
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final String? errorCode;

  const ApiResponse({
    required this.success,
    this.data,
    this.error,
    this.errorCode,
  });

  factory ApiResponse.success(T data) {
    return ApiResponse(
      success: true,
      data: data,
    );
  }

  factory ApiResponse.error(String error, [String? errorCode]) {
    return ApiResponse(
      success: false,
      error: error,
      errorCode: errorCode,
    );
  }

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (json.containsKey('error')) {
      return ApiResponse.error(
        json['error'] as String,
        json['error_code'] as String?,
      );
    }

    return ApiResponse.success(fromJson(json));
  }
}

/// Entry class for UI compatibility (hierarchical display)
class Entry {
  final String id;
  final String title;
  final String type; // 'storage', 'box', 'item'
  final String? description;
  final int itemCount;
  final List<Entry> children;
  final DateTime? createdAt;
  final double? fillPercentage;

  const Entry({
    required this.id,
    required this.title,
    required this.type,
    this.description,
    this.itemCount = 0,
    this.children = const [],
    this.createdAt,
    this.fillPercentage,
  });

  /// Creates Entry from Storage
  factory Entry.fromStorage(Storage storage, List<Entry> boxEntries) {
    return Entry(
      id: storage.id,
      title: storage.name,
      type: 'storage',
      description: storage.description,
      itemCount: storage.boxesCount,
      children: boxEntries,
      createdAt: storage.createdAt,
      fillPercentage: storage.fillPercentage,
    );
  }

  /// Creates Entry from StorageBox
  factory Entry.fromBox(StorageBox box, List<Entry> itemEntries) {
    return Entry(
      id: box.id,
      title: box.name,
      type: 'box',
      description: box.description,
      itemCount: box.itemsCount,
      children: itemEntries,
      createdAt: box.createdAt,
      fillPercentage: box.fillPercentage,
    );
  }

  /// Creates Entry from Item
  factory Entry.fromItem(Item item) {
    return Entry(
      id: item.id,
      title: item.name,
      type: 'item',
      description: item.description,
      itemCount: 1,
      children: const [],
      createdAt: item.createdAt,
    );
  }
}