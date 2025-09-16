import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Item Image Path Tests', () {
    test('Item correctly handles valid image path', () {
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'A test item with image',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: '/valid/path/to/image.jpg',
        metadata: null,
      );

      expect(item.imagePath, '/valid/path/to/image.jpg');
    });

    test('Item correctly handles null image path', () {
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'A test item without image',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: null,
        metadata: null,
      );

      expect(item.imagePath, null);
    });

    test('Item correctly handles empty image path', () {
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'A test item with empty image path',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: '',
        metadata: null,
      );

      expect(item.imagePath, '');
    });

    test('Item.fromJson correctly parses image_path from JSON', () {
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
      
      expect(item.imagePath, '/path/to/image.jpg');
    });

    test('Item.fromJson correctly handles null image_path in JSON', () {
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
      
      expect(item.imagePath, null);
    });

    test('Item.toJson correctly serializes image_path', () {
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'A test item with image',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: '/path/to/image.jpg',
        metadata: null,
      );

      final json = item.toJson();
      
      expect(json['image_path'], '/path/to/image.jpg');
    });

    test('Item.toJson correctly handles null image_path', () {
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'A test item without image',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: null,
        metadata: null,
      );

      final json = item.toJson();
      
      expect(json['image_path'], null);
    });
  });
}