import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Image Flow Tests', () {
    test('Item creation and image path handling', () {
      // Use a mock path to simulate an image
      final testImagePath = '/test/path/to/image.jpg';
      
      // Create an item with image path
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'Test Description',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: testImagePath, // Use the actual file path without file:// prefix
        metadata: null,
      );
      
      // Convert to JSON and back
      final json = item.toJson();
      print('Item JSON: $json');
      
      // Check that image_path is in the JSON without file:// prefix
      expect(json['image_path'], testImagePath);
      expect(json['image_path'], isNot(startsWith('file://')));
      
      // Convert back from JSON
      final itemFromJson = Item.fromJson(json);
      
      // Check that imagePath is preserved without file:// prefix
      expect(itemFromJson.imagePath, testImagePath);
      expect(itemFromJson.imagePath, isNot(startsWith('file://')));
    });
    
    test('Item with null image path handling', () {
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
      
      // Convert to JSON
      final json = item.toJson();
      print('Item JSON without imagePath: $json');
      
      // Check that image_path is null in the JSON
      expect(json['image_path'], null);
      
      // Convert back from JSON
      final itemFromJson = Item.fromJson(json);
      
      // Check that imagePath is null
      expect(itemFromJson.imagePath, null);
    });
  });
}