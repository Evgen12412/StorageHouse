import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/models/storage_models.dart';
import 'package:kladovka/services/storage_service.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

void main() {
  group('Item Image Path Integration Tests', () {
    late StorageService storageService;
    
    setUpAll(() async {
      // Initialize the binding
      TestWidgetsFlutterBinding.ensureInitialized();
      
      // Initialize the storage service
      storageService = StorageService.instance;
      await storageService.initialize();
    });
    
    test('Create and retrieve item with imagePath', () async {
      // Create a temporary file to simulate an image
      final appDir = await getApplicationDocumentsDirectory();
      final testFile = File(path.join(appDir.path, 'test_image.jpg'));
      await testFile.writeAsString('test image content');
      
      // Create a storage first
      final storageRequest = CreateStorageRequest(
        name: 'Test Storage',
        description: 'Test storage for item image path integration test',
      );
      
      final storageResponse = await storageService.createStorage(storageRequest);
      expect(storageResponse.success, true);
      expect(storageResponse.data, isNotNull);
      
      final storage = storageResponse.data!;
      
      // Create a box in the storage
      final boxRequest = CreateStorageBoxRequest(
        storageId: storage.id,
        name: 'Test Box',
        description: 'Test box for item image path integration test',
      );
      
      final boxResponse = await storageService.createStorageBox(boxRequest);
      expect(boxResponse.success, true);
      expect(boxResponse.data, isNotNull);
      
      final box = boxResponse.data!;
      
      // Create an item with imagePath
      final itemData = {
        'box_id': box.id,
        'title': 'Test Item with Image',
        'description': 'Test item with image path',
        'quantity': 1,
        'image_path': testFile.path, // Use the actual file path
      };
      
      print('Creating item with data: $itemData');
      
      final createResponse = await storageService.createItem(itemData);
      print('Create item response: ${createResponse.success}, error: ${createResponse.error}');
      
      if (createResponse.data != null) {
        print('Created item ID: ${createResponse.data!.id}');
        print('Created item image path: ${createResponse.data!.imagePath}');
      }
      
      expect(createResponse.success, true);
      expect(createResponse.data, isNotNull);
      expect(createResponse.data!.imagePath, testFile.path);
      
      // Retrieve the item by box ID
      final getItemsResponse = await storageService.getItemsByBox(box.id);
      print('Get items response: ${getItemsResponse.success}, items count: ${getItemsResponse.data?.length}');
      
      if (getItemsResponse.data != null && getItemsResponse.data!.isNotEmpty) {
        final retrievedItem = getItemsResponse.data!.firstWhere(
          (item) => item.id == createResponse.data!.id,
          orElse: () => getItemsResponse.data!.first,
        );
        print('Retrieved item ID: ${retrievedItem.id}');
        print('Retrieved item image path: ${retrievedItem.imagePath}');
        
        expect(retrievedItem.imagePath, testFile.path);
      }
      
      // Clean up
      await testFile.delete();
    });
    
    tearDownAll(() async {
      // Clean up the storage service
      await storageService.cleanup();
    });
  });
}