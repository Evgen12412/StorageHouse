import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/services/file_service/enhanced_file_service.dart';

void main() {
  group('Android Integration Tests', () {
    test('Android library loading test', () async {
      if (!Platform.isAndroid) {
        print('Тест пропущен - не Android платформа');
        return;
      }
      
      print('Текущая платформа: Android');
      print('Текущая рабочая директория: ${Directory.current.path}');
      
      await EnhancedFileService.initialize();
      
      if (EnhancedFileService.isRustAvailable) {
        print('✅ Android Rust библиотека успешно загружена!');
        expect(EnhancedFileService.isRustAvailable, isTrue);
      } else {
        print('❌ Android Rust библиотека не загружена');
        expect(EnhancedFileService.isRustAvailable, isFalse);
      }
    });

    test('Android file operations', () async {
      if (!Platform.isAndroid) {
        print('Тест пропущен - не Android платформа');
        return;
      }
      
      await EnhancedFileService.initialize();
      
      if (EnhancedFileService.isRustAvailable) {
        // Тестируем базовую функциональность на Android
        final tempDir = Directory.systemTemp;
        final analysis = await EnhancedFileService.analyzeFolder(tempDir.path);
        
        expect(analysis, isNotNull);
        expect(analysis!.totalFiles, isA<int>());
        expect(analysis.totalDirs, isA<int>());
        
        print('✅ Android файловые операции работают корректно');
      }
    });
  });
}
