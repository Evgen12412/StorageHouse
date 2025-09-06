import 'package:flutter_test/flutter_test.dart';
import 'package:kladovka/services/file_service/enhanced_file_service.dart';
import 'dart:io';

void main() {
  group('Rust Integration Tests', () {
    setUp(() async {
      await EnhancedFileService.initialize();
    });

    test('Rust backend availability check', () {
      expect(EnhancedFileService.isRustAvailable, isA<bool>());
    });

    test('File size formatting', () {
      expect(EnhancedFileService.formatFileSize(1024), equals('1.0 KB'));
      expect(EnhancedFileService.formatFileSize(1024 * 1024), equals('1.0 MB'));
      expect(EnhancedFileService.formatFileSize(1024 * 1024 * 1024), equals('1.0 GB'));
      expect(EnhancedFileService.formatFileSize(512), equals('512 B'));
    });

    test('Disk info for temp directory', () async {
      final tempDir = Directory.systemTemp;
      final diskInfo = await EnhancedFileService.getDiskInfo(tempDir.path);
      
      if (EnhancedFileService.isRustAvailable) {
        expect(diskInfo, isNotNull);
        expect(diskInfo!['exists'], isTrue);
      } else {
        expect(diskInfo, isNull);
      }
    });

    test('Folder analysis for temp directory', () async {
      final tempDir = Directory.systemTemp;
      final analysis = await EnhancedFileService.analyzeFolder(tempDir.path);
      
      if (EnhancedFileService.isRustAvailable) {
        expect(analysis, isNotNull);
        expect(analysis!.totalFiles, isA<int>());
        expect(analysis.totalDirs, isA<int>());
        expect(analysis.totalSize, isA<int>());
        expect(analysis.files, isA<List>());
      } else {
        expect(analysis, isNull);
      }
    });

    test('Search files in temp directory', () async {
      final tempDir = Directory.systemTemp;
      final searchResult = await EnhancedFileService.searchFiles(
        tempDir.path, 
        'test', 
        searchContent: false
      );
      
      if (EnhancedFileService.isRustAvailable) {
        expect(searchResult, isNotNull);
        expect(searchResult!.query, equals('test'));
        expect(searchResult.results, isA<List>());
        expect(searchResult.totalFound, isA<int>());
      } else {
        expect(searchResult, isNull);
      }
    });
  });
}
