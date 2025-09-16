import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JSON Encoding Tests', () {
    test('JSON encoding/decoding with file:// prefix', () {
      // Simulate the itemData that would be sent to the backend
      final itemData = <String, dynamic>{
        'box_id': 'test-box-id',
        'title': 'Test Item',
        'description': 'Test Description',
        'quantity': 1,
        'image_path': 'file:///path/to/image.jpg',
      };
      
      print('Original item data: $itemData');
      
      // Encode to JSON
      final jsonString = jsonEncode(itemData);
      print('JSON string: $jsonString');
      
      // Decode from JSON
      final decodedData = jsonDecode(jsonString) as Map<String, dynamic>;
      print('Decoded item data: $decodedData');
      
      // Check that image_path is preserved
      expect(decodedData['image_path'], 'file:///path/to/image.jpg');
    });
    
    test('JSON encoding/decoding with special characters', () {
      // Simulate the itemData that would be sent to the backend
      final itemData = <String, dynamic>{
        'box_id': 'test-box-id',
        'title': 'Test Item',
        'description': 'Test Description',
        'quantity': 1,
        'image_path': 'file:///path/to/image with spaces.jpg',
      };
      
      print('Original item data with spaces: $itemData');
      
      // Encode to JSON
      final jsonString = jsonEncode(itemData);
      print('JSON string with spaces: $jsonString');
      
      // Decode from JSON
      final decodedData = jsonDecode(jsonString) as Map<String, dynamic>;
      print('Decoded item data with spaces: $decodedData');
      
      // Check that image_path is preserved
      expect(decodedData['image_path'], 'file:///path/to/image with spaces.jpg');
    });
  });
}