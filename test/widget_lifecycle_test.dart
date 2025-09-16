import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/presentation/screens/item_management_screen.dart';
import 'package:kladovka/presentation/screens/frame_show_list.dart';
import 'package:kladovka/models/storage_models.dart'; // Import the models

void main() {
  group('Widget Lifecycle Tests', () {
    setUpAll(() {
      // Ensure proper widget binding initialization for tests
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    testWidgets('App initializes without errors', (WidgetTester tester) async {
      // Import the main app widget directly
      await tester.pumpWidget(
        const MaterialApp(
          home: FrameShowList(),
        ),
      );
      expect(find.text('Мои хранилища'), findsOneWidget);
    });

    testWidgets('Item management screen can be instantiated', (WidgetTester tester) async {
      // Create a mock StorageBox for testing
      final mockBox = StorageBox(
        id: 'test-box-id',
        storageId: 'test-storage-id',
        name: 'Test Box',
        description: 'A test box for items',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        itemsCount: 3,
        fillPercentage: 50.0,
        maxCapacity: 10,
        imagePath: null,
      );
      
      await tester.pumpWidget(
        MaterialApp(
          home: ItemManagementScreen(box: mockBox),
        ),
      );
      
      expect(find.text('Предметы в "Test Box"'), findsOneWidget);
    });

    testWidgets('FrameShowList screen initializes correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FrameShowList(),
        ),
      );
      
      expect(find.text('Мои хранилища'), findsOneWidget);
    });
  });
}