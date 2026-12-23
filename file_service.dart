import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Сохранение и выбор файлов через системные окна Android.
class FileService {
  static const MethodChannel _channel = MethodChannel('nodeflow/files');

  /// Предлагает сохранить файл.
  /// true: файл сохранён, false: пользователь отменил, null: ошибка.
  static Future<bool?> saveFile(String name, Uint8List bytes) async {
    try {
      final ok = await _channel.invokeMethod<bool>(
        'saveFile',
        {'name': name, 'bytes': bytes},
      );
      return ok ?? false;
    } catch (_) {
      return null;
    }
  }

  /// Предлагает выбрать файл. Возвращает null, если выбор отменён.
  /// При ошибке выбрасывает исключение.
  static Future<Uint8List?> pickFile() {
    return _channel.invokeMethod<Uint8List>('pickFile');
  }
}
