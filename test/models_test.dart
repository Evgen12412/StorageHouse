import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Backend Integration - Basic Tests', () {
    test('Storage models serialization works correctly', () {
      final now = DateTime.now();
      
      // Test Storage model
      final storage = Storage(
        id: 'test-storage-123',
        name: 'Test Storage',
        description: 'A test storage for verification',
        createdAt: now,
        updatedAt: now,
        boxesCount: 3,
        totalItemsCount: 15,
        fillPercentage: 68.5,
      );
      
      // Test JSON serialization
      final json = storage.toJson();
      expect(json['id'], equals('test-storage-123'));
      expect(json['name'], equals('Test Storage'));
      expect(json['boxes_count'], equals(3));
      expect(json['total_items_count'], equals(15));
      expect(json['fill_percentage'], equals(68.5));
      
      // Test JSON deserialization
      final recreated = Storage.fromJson(json);
      expect(recreated.id, equals(storage.id));
      expect(recreated.name, equals(storage.name));
      expect(recreated.boxesCount, equals(storage.boxesCount));
      expect(recreated.totalItemsCount, equals(storage.totalItemsCount));
      expect(recreated.fillPercentage, equals(storage.fillPercentage));
    });
    
    test('Entry creation from storage model works', () {
      final now = DateTime.now();
      
      final storage = Storage(
        id: 'entry-test-456',
        name: 'Entry Test Storage',
        description: 'Storage for entry testing',
        createdAt: now,
        updatedAt: now,
        boxesCount: 2,
        totalItemsCount: 8,
        fillPercentage: 45.0,
      );
      
      // Create entry from storage
      final entry = Entry.fromStorage(storage, []);
      
      expect(entry.id, equals('entry-test-456'));
      expect(entry.title, equals('Entry Test Storage'));
      expect(entry.type, equals('storage'));
      expect(entry.description, equals('Storage for entry testing'));
      expect(entry.itemCount, equals(2)); // boxesCount for storage
      expect(entry.fillPercentage, equals(45.0));
      expect(entry.children, isEmpty);
    });
    
    test('StorageStats model works correctly', () {
      final stats = StorageStats(
        totalStorages: 4,
        totalBoxes: 12,
        totalItems: 87,
        averageFillPercentage: 73.2,
      );
      
      expect(stats.totalStorages, equals(4));
      expect(stats.totalBoxes, equals(12));
      expect(stats.totalItems, equals(87));
      expect(stats.averageFillPercentage, equals(73.2));
      expect(stats.freeSpacePercentage, equals('27%'));
      
      // Test JSON deserialization
      final json = {
        'total_storages': 4,
        'total_boxes': 12,
        'total_items': 87,
        'average_fill_percentage': 73.2,
      };
      
      final statsFromJson = StorageStats.fromJson(json);
      expect(statsFromJson.totalStorages, equals(4));
      expect(statsFromJson.freeSpacePercentage, equals('27%'));
    });
    
    test('CreateStorageRequest DTO works', () {
      final request = CreateStorageRequest(
        name: 'New Storage',
        description: 'A newly created storage',
      );
      
      final json = request.toJson();
      expect(json['name'], equals('New Storage'));
      expect(json['description'], equals('A newly created storage'));
    });
    
    test('ApiResponse wrapper works correctly', () {
      // Test success response
      final successResponse = ApiResponse.success('test data');
      expect(successResponse.success, isTrue);
      expect(successResponse.data, equals('test data'));
      expect(successResponse.error, isNull);
      
      // Test error response
      final errorResponse = ApiResponse.error('Test error message', 'TEST_ERROR');
      expect(errorResponse.success, isFalse);
      expect(errorResponse.data, isNull);
      expect(errorResponse.error, equals('Test error message'));
      expect(errorResponse.errorCode, equals('TEST_ERROR'));
    });
    
    test('Entry hierarchy creation works', () {
      final now = DateTime.now();
      
      // Create item entries
      final item1 = Item(
        id: 'item-1',
        boxId: 'box-1',
        name: 'Test Item 1',
        description: 'First test item',
        createdAt: now,
        updatedAt: now,
      );
      
      final item2 = Item(
        id: 'item-2', 
        boxId: 'box-1',
        name: 'Test Item 2',
        description: 'Second test item',
        createdAt: now,
        updatedAt: now,
      );
      
      final itemEntries = [
        Entry.fromItem(item1),
        Entry.fromItem(item2),
      ];
      
      // Create box entry
      final box = StorageBox(
        id: 'box-1',
        storageId: 'storage-1',
        name: 'Test Box',
        description: 'A test box',
        createdAt: now,
        updatedAt: now,
        itemsCount: 2,
        fillPercentage: 60.0,
        maxCapacity: 10,
      );
      
      final boxEntry = Entry.fromBox(box, itemEntries);
      
      expect(boxEntry.type, equals('box'));
      expect(boxEntry.children.length, equals(2));
      expect(boxEntry.children[0].type, equals('item'));
      expect(boxEntry.children[1].type, equals('item'));
    });
  });
}