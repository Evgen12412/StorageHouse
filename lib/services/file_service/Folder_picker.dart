import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class FolderPicker {
  static Future<String?> pickFolder() async {
    try {
      // Для Android 11+ используем MANAGE_EXTERNAL_STORAGE
      if (await Permission.manageExternalStorage.isRestricted) {
        // Если приложение не может запросить это разрешение
        return await _openFolderPickerDirectly();
      }

      final status = await Permission.manageExternalStorage.request();
      
      if (status.isGranted) {
        return await _openFolderPickerDirectly();
      } else {
        // Пробуем с обычным storage permission для старых версий
        final storageStatus = await Permission.storage.request();
        if (storageStatus.isGranted) {
          return await _openFolderPickerDirectly();
        } else {
          // Открываем настройки приложения для ручного предоставления разрешений
          await openAppSettings();
          return null;
        }
      }
    } catch (e) {
      // В случае ошибки пробуем открыть без проверки разрешений
      return await _openFolderPickerDirectly();
    }
  }

  static Future<String?> _openFolderPickerDirectly() async {
    try {
      return await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Выберите папку',
      );
    } catch (e) {
      rethrow;
    }
  }
}