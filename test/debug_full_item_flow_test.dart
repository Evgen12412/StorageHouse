import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Full Item Flow Tests', () {
    test('Item creation flow with imagePath', () {
      // Simulate the itemData that would be sent to the backend
      final itemData = <String, dynamic>{
        'box_id': 'test-box-id',
        'title': 'Test Item',
        'description': 'Test Description',
        'quantity': 1,
        'image_path': '/path/to/image.jpg',
      };
      
      print('Item data sent to backend: $itemData');
      
      // Simulate the JSON that would be sent to the Rust backend
      final jsonString = '{"box_id":"test-box-id","title":"Test Item","description":"Test Description","quantity":1,"image_path":"/path/to/image.jpg"}';
      print('JSON string sent to backend: $jsonString');
      
      // Simulate the ItemResponse that would be returned from the backend
      final itemResponseJson = {
        'id': 'test-item-id',
        'box_id': 'test-box-id',
        'name': 'Test Item',
        'description': 'Test Description',
        'created_at': '2025-09-16T18:52:14.571318Z',
        'updated_at': '2025-09-16T18:52:14.571318Z',
        'image_path': '/path/to/image.jpg',
        'metadata': null,
      };
      
      print('Item response from backend: $itemResponseJson');
      
      // Convert the response to an Item object
      final item = Item.fromJson(itemResponseJson);
      
      // Check that imagePath is preserved
      expect(item.imagePath, '/path/to/image.jpg');
    });
    
    test('Item creation flow without imagePath', () {
      // Simulate the itemData that would be sent to the backend
      final itemData = <String, dynamic>{
        'box_id': 'test-box-id',
        'title': 'Test Item',
        'description': 'Test Description',
        'quantity': 1,
        // No image_path field
      };
      
      print('Item data sent to backend without imagePath: $itemData');
      
      // Simulate the JSON that would be sent to the Rust backend
      final jsonString = '{"box_id":"test-box-id","title":"Test Item","description":"Test Description","quantity":1}';
      print('JSON string sent to backend without imagePath: $jsonString');
      
      // Simulate the ItemResponse that would be returned from the backend
      final itemResponseJson = {
        'id': 'test-item-id',
        'box_id': 'test-box-id',
        'name': 'Test Item',
        'description': 'Test Description',
        'created_at': '2025-09-16T18:52:14.571318Z',
        'updated_at': '2025-09-16T18:52:14.571318Z',
        'image_path': null, // This should be null
        'metadata': null,
      };
      
      print('Item response from backend without imagePath: $itemResponseJson');
      
      // Convert the response to an Item object
      final item = Item.fromJson(itemResponseJson);
      
      // Check that imagePath is null
      expect(item.imagePath, null);
    });
  });
}