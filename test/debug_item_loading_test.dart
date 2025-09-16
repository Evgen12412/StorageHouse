import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Debug Item Loading', () {
    test('Check item creation and loading', () {
      // Simulate what happens when an item is created with an image
      final createdItem = Item(
        id: 'test-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'Test Description',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: '/Users/test/Documents/item_images/test_image.jpg',
        metadata: null,
      );
      
      print('Created item image path: ${createdItem.imagePath}');
      
      // Convert to JSON (what gets sent to backend)
      final json = createdItem.toJson();
      print('JSON sent to backend: $json');
      
      // Simulate what the backend returns (what gets received from backend)
      final responseJson = {
        'id': 'test-id',
        'box_id': 'test-box-id',
        'name': 'Test Item',
        'description': 'Test Description',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
        'image_path': '/Users/test/Documents/item_images/test_image.jpg',
        'metadata': null,
      };
      
      print('JSON received from backend: $responseJson');
      
      // Convert back to Item (what happens in the app)
      final loadedItem = Item.fromJson(responseJson);
      
      print('Loaded item image path: ${loadedItem.imagePath}');
      
      // Verify the image path is preserved
      expect(loadedItem.imagePath, isNotNull);
      expect(loadedItem.imagePath, '/Users/test/Documents/item_images/test_image.jpg');
    });
  });
}