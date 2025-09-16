import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';
import 'dart:io';

void main() {
  group('Comprehensive Image Flow Tests', () {
    test('Complete flow from image creation to display', () {
      // Simulate the flow:
      // 1. Create an item with image path (like when adding an item)
      final itemWithImage = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'Test Description',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: '/test/path/to/image.jpg', // Path without file:// prefix
        metadata: null,
      );
      
      // 2. Convert to JSON (like when sending to backend)
      final json = itemWithImage.toJson();
      print('Item JSON sent to backend: $json');
      
      // 3. Simulate backend response (like when retrieving from database)
      // This would be what the Rust backend returns
      final backendResponse = {
        'id': 'test-item-id',
        'box_id': 'test-box-id',
        'name': 'Test Item',
        'description': 'Test Description',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
        'image_path': '/test/path/to/image.jpg', // Path without file:// prefix
        'metadata': null,
      };
      
      // 4. Convert back to Item (like when received from backend)
      final itemFromBackend = Item.fromJson(backendResponse);
      
      // 5. Verify the image path is correctly handled
      expect(itemFromBackend.imagePath, '/test/path/to/image.jpg');
      expect(itemFromBackend.imagePath, isNot(startsWith('file://')));
      
      // 6. Verify we can create a File object from the path
      final file = File(itemFromBackend.imagePath!);
      expect(file.path, '/test/path/to/image.jpg');
    });
    
    test('Item without image path handling', () {
      // Create an item without imagePath
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'Test Description',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: null,
        metadata: null,
      );
      
      // Convert to JSON and back
      final json = item.toJson();
      final itemFromJson = Item.fromJson(json);
      
      // Check that imagePath is null
      expect(itemFromJson.imagePath, null);
    });
  });
}