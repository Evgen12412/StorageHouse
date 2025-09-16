import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Item Image Path Tests', () {
    test('Item toJson and fromJson with imagePath', () {
      // Create an item with imagePath
      final item = Item(
        id: 'test-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'Test Description',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: '/path/to/image.jpg',
        metadata: null,
      );
      
      // Convert to JSON
      final json = item.toJson();
      print('Item JSON: $json');
      
      // Check that image_path is in the JSON
      expect(json['image_path'], '/path/to/image.jpg');
      
      // Convert back from JSON
      final itemFromJson = Item.fromJson(json);
      
      // Check that imagePath is preserved
      expect(itemFromJson.imagePath, '/path/to/image.jpg');
    });
    
    test('Item with null imagePath', () {
      // Create an item without imagePath
      final item = Item(
        id: 'test-id',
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