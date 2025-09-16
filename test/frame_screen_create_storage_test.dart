import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/presentation/screens/frame_screen_create_storage.dart';

void main() {
  group('FrameScreenCreateStorage Tests', () {
    testWidgets('Screen should build without errors', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(
        MaterialApp(
          home: const FrameScreenCreateStorage(),
        ),
      );

      // Verify that the screen builds
      expect(find.byType(FrameScreenCreateStorage), findsOneWidget);
      
      // Verify that key elements are present
      expect(find.text('\u0421\u043e\u0437\u0434\u0430\u0442\u044c \u0445\u0440\u0430\u043d\u0438\u043b\u0438\u0449\u0435'), findsOneWidget);
      expect(find.text('\u041d\u043e\u0432\u043e\u0435 \u0445\u0440\u0430\u043d\u0438\u043b\u0438\u0449\u0435'), findsOneWidget);
      expect(find.text('\u041e\u0441\u043d\u043e\u0432\u043d\u0430\u044f \u0438\u043d\u0444\u043e\u0440\u043c\u0430\u0446\u0438\u044f'), findsOneWidget);
      expect(find.text('\u041f\u043e\u043b\u0435\u0437\u043d\u044b\u0435 \u0441\u043e\u0432\u0435\u0442\u044b'), findsOneWidget);
    });

    testWidgets('Form fields should be present', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const FrameScreenCreateStorage(),
        ),
      );

      // Wait for any async initialization
      await tester.pumpAndSettle();

      // Verify form fields exist
      expect(find.byType(TextFormField), findsAtLeast(2)); // Name and description fields
      
      // Verify icons in bottom navigation
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byIcon(Icons.save), findsOneWidget);
      expect(find.byIcon(Icons.clear_all), findsOneWidget);
    });

    testWidgets('Help dialog should open', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const FrameScreenCreateStorage(),
        ),
      );

      // Wait for any async initialization
      await tester.pumpAndSettle();

      // Tap help button
      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pumpAndSettle();

      // Verify help dialog appears
      expect(find.text('\u041f\u043e\u043c\u043e\u0449\u044c'), findsOneWidget);
      expect(find.text('\u041a\u0430\u043a \u0441\u043e\u0437\u0434\u0430\u0442\u044c \u0445\u0440\u0430\u043d\u0438\u043b\u0438\u0449\u0435:'), findsOneWidget);
    });
  });
}