import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Item Image Tests', () {
    test('Item.fromJson correctly parses image_path', () {
      final json = {
        'id': 'test-item-id',
        'box_id': 'test-box-id',
        'name': 'Test Item',
        'description': 'A test item with image',
        'created_at': '2023-01-01T00:00:00Z',
        'updated_at': '2023-01-01T00:00:00Z',
        'image_path': '/path/to/image.jpg',
        'metadata': null,
      };

      final item = Item.fromJson(json);
      
      expect(item.id, 'test-item-id');
      expect(item.boxId, 'test-box-id');
      expect(item.name, 'Test Item');
      expect(item.description, 'A test item with image');
      expect(item.imagePath, '/path/to/image.jpg');
      expect(item.metadata, null);
    });

    test('Item.fromJson handles null image_path', () {
      final json = {
        'id': 'test-item-id',
        'box_id': 'test-box-id',
        'name': 'Test Item',
        'description': 'A test item without image',
        'created_at': '2023-01-01T00:00:00Z',
        'updated_at': '2023-01-01T00:00:00Z',
        'image_path': null,
        'metadata': null,
      };

      final item = Item.fromJson(json);
      
      expect(item.id, 'test-item-id');
      expect(item.boxId, 'test-box-id');
      expect(item.name, 'Test Item');
      expect(item.description, 'A test item without image');
      expect(item.imagePath, null);
      expect(item.metadata, null);
    });

    test('Item.fromJson handles missing image_path', () {
      final json = {
        'id': 'test-item-id',
        'box_id': 'test-box-id',
        'name': 'Test Item',
        'description': 'A test item without image',
        'created_at': '2023-01-01T00:00:00Z',
        'updated_at': '2023-01-01T00:00:00Z',
        'metadata': null,
      };

      final item = Item.fromJson(json);
      
      expect(item.id, 'test-item-id');
      expect(item.boxId, 'test-box-id');
      expect(item.name, 'Test Item');
      expect(item.description, 'A test item without image');
      expect(item.imagePath, null);
      expect(item.metadata, null);
    });
  });
}