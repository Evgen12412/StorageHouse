import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/services/file_service/enhanced_file_service.dart';

void main() {
  group('App Integration Tests', () {
    testWidgets('App initializes without errors', (WidgetTester tester) async {
      // Инициализируем сервисы
      await EnhancedFileService.initialize();
      
      // Проверяем, что сервис инициализирован
      expect(EnhancedFileService.isRustAvailable, isA<bool>());
      
      print('Rust бэкенд доступен: ${EnhancedFileService.isRustAvailable}');
    });

    test('File service basic functionality', () async {
      await EnhancedFileService.initialize();
      
      // Тестируем форматирование размера файла
      expect(EnhancedFileService.formatFileSize(1024), equals('1.0 KB'));
      expect(EnhancedFileService.formatFileSize(1048576), equals('1.0 MB'));
      expect(EnhancedFileService.formatFileSize(1073741824), equals('1.0 GB'));
    });

    test('Rust backend availability', () async {
      await EnhancedFileService.initialize();
      
      if (EnhancedFileService.isRustAvailable) {
        print('✅ Rust бэкенд успешно загружен и готов к работе');
        
        // Тестируем базовую функциональность
        final tempDir = Directory.systemTemp;
        final analysis = await EnhancedFileService.analyzeFolder(tempDir.path);
        
        expect(analysis, isNotNull);
        expect(analysis!.totalFiles, isA<int>());
        expect(analysis.totalDirs, isA<int>());
        expect(analysis.totalSize, isA<int>());
      } else {
        print('❌ Rust бэкенд недоступен');
        fail('Rust бэкенд должен быть доступен для полной функциональности');
      }
    });
  });
}
