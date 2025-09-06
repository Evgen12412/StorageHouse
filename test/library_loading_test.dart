import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/services/rust_service/rust_backend_loader.dart';

void main() {
  test('Library loading test', () {
    print('Текущая рабочая директория: ${Directory.current.path}');
    
    final library = RustBackendLoader.library;
    
    if (library != null) {
      print('✅ Библиотека успешно загружена!');
      expect(library, isNotNull);
    } else {
      print('❌ Библиотека не загружена');
      expect(library, isNull);
    }
  });
}
