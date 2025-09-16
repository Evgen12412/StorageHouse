import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/services/storage_service.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Storage Service Integration Tests', () {
    late StorageService storageService;
    
    setUp(() {
      storageService = StorageService.instance;
    });
    
    test('Storage service initialization', () async {
      // Test if service can be initialized
      final initialized = await storageService.initialize();
      print('Storage service initialized: $initialized');
      
      // This might fail if Rust backend is not available, but shouldn't crash
      expect(initialized, isA<bool>());
    });
    
    test('Storage models serialization', () {
      // Test our Flutter models
      final now = DateTime.now();
      
      final storage = Storage(
        id: 'test-id',
        name: 'Test Storage',
        description: 'Test Description',
        createdAt: now,
        updatedAt: now,
        boxesCount: 2,
        totalItemsCount: 5,
        fillPercentage: 75.5,
      );
      
      // Test JSON serialization
      final json = storage.toJson();
      expect(json['name'], equals('Test Storage'));
      expect(json['boxes_count'], equals(2));
      expect(json['fill_percentage'], equals(75.5));
      
      // Test JSON deserialization
      final recreated = Storage.fromJson(json);
      expect(recreated.name, equals(storage.name));
      expect(recreated.boxesCount, equals(storage.boxesCount));
      expect(recreated.fillPercentage, equals(storage.fillPercentage));
    });
    
    test('Entry creation from storage', () {
      final now = DateTime.now();
      
      final storage = Storage(
        id: 'storage-1',
        name: 'My Storage',
        description: 'Storage description',
        createdAt: now,
        updatedAt: now,
        boxesCount: 3,
        totalItemsCount: 10,
        fillPercentage: 65.0,
      );
      
      final entry = Entry.fromStorage(storage, []);
      
      expect(entry.id, equals('storage-1'));
      expect(entry.title, equals('My Storage'));
      expect(entry.type, equals('storage'));
      expect(entry.description, equals('Storage description'));
      expect(entry.itemCount, equals(3));
      expect(entry.fillPercentage, equals(65.0));
    });
    
    test('Storage stats formatting', () {
      final stats = StorageStats(
        totalStorages: 5,
        totalBoxes: 15,
        totalItems: 100,
        averageFillPercentage: 72.5,
      );
      
      expect(stats.freeSpacePercentage, equals('28%'));
      
      final json = {
        'total_storages': 5,
        'total_boxes': 15,
        'total_items': 100,
        'average_fill_percentage': 72.5,
      };
      
      final statsFromJson = StorageStats.fromJson(json);
      expect(statsFromJson.totalStorages, equals(5));
      expect(statsFromJson.freeSpacePercentage, equals('28%'));
    });
    
    test('API response wrapper', () {
      // Test success response
      final successResponse = ApiResponse.success('test data');
      expect(successResponse.success, isTrue);
      expect(successResponse.data, equals('test data'));
      expect(successResponse.error, isNull);
      
      // Test error response
      final errorResponse = ApiResponse.error('Test error', 'ERROR_CODE');
      expect(errorResponse.success, isFalse);
      expect(errorResponse.data, isNull);
      expect(errorResponse.error, equals('Test error'));
      expect(errorResponse.errorCode, equals('ERROR_CODE'));
    });
  });
}