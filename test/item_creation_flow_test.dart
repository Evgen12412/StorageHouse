import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';

void main() {
  group('Item Creation Flow Tests', () {
    test('Complete item creation flow with image', () async {
      // Simulate creating an item with an image
      final tempDir = await Directory.systemTemp.createTemp('test_images');
      final tempImageFile = File('${tempDir.path}/test_image.jpg');
      await tempImageFile.writeAsString('fake image data');
      
      // Simulate the image saving process
      final appDir = await Directory.systemTemp.createTemp('app_data');
      final imagesDir = Directory('${appDir.path}/item_images');
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }
      
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'item_${timestamp}.jpg';
      final savedPath = '${imagesDir.path}/$fileName';
      final copiedFile = await tempImageFile.copy(savedPath);
      
      // Verify the image was saved
      expect(await copiedFile.exists(), true);
      expect(await copiedFile.length(), greaterThan(0));
      
      // Create an item with the saved image path
      final item = Item(
        id: 'test-item-id',
        boxId: 'test-box-id',
        name: 'Test Item',
        description: 'A test item with image',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imagePath: savedPath,
        metadata: null,
      );
      
      // Verify the item has the correct image path
      expect(item.imagePath, savedPath);
      
      // Test JSON serialization/deserialization
      final json = item.toJson();
      final itemFromJson = Item.fromJson(json);
      
      expect(itemFromJson.imagePath, savedPath);
      
      // Clean up
      await tempDir.delete(recursive: true);
      await appDir.delete(recursive: true);
    });
    
    test('Item creation flow without image', () {
      // Create an item without an image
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
      
      // Verify the item has no image path
      expect(item.imagePath, null);
      
      // Test JSON serialization/deserialization
      final json = item.toJson();
      final itemFromJson = Item.fromJson(json);
      
      expect(itemFromJson.imagePath, null);
    });
  });
}