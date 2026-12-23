import 'dart:convert';
import 'dart:typed_data';
import 'file_service.dart';
import 'image_service.dart';
import 'models.dart';
import 'storage.dart';

/// Экспорт и импорт сохранений в файл. Картинки кладутся прямо в файл.
class Transfer {
  /// Имя файла без символов, которые нельзя использовать.
  static String safeName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim();
    return cleaned.isEmpty ? 'nodeflow' : cleaned;
  }

  static Future<Map<String, dynamic>> _exportOne(SaveInfo info) async {
    final data = await Storage.loadDiagram(info.id);
    final images = <String, String>{};
    for (final b in data.blocks) {
      final path = b.imagePath;
      if (path == null) continue;
      final encoded = await readImageBase64(path);
      if (encoded != null) images['${b.id}'] = encoded;
    }
    return {'name': info.name, 'diagram': data.toJson(), 'images': images};
  }

  /// Сохраняет выбранные сохранения в файл.
  /// true: сохранено, false: отменено, null: ошибка.
  static Future<bool?> exportSaves(List<SaveInfo> saves, String fileName) async {
    try {
      final items = <Map<String, dynamic>>[];
      for (final s in saves) {
        items.add(await _exportOne(s));
      }
      final json = jsonEncode({'app': 'NodeFlow', 'version': 1, 'saves': items});
      final bytes = Uint8List.fromList(utf8.encode(json));
      return await FileService.saveFile(fileName, bytes);
    } catch (_) {
      return null;
    }
  }

  /// Читает файл и добавляет сохранения из него.
  /// Возвращает число добавленных, -1 при ошибке, null если выбор отменён.
  static Future<int?> importSaves() async {
    final Uint8List? bytes;
    try {
      bytes = await FileService.pickFile();
    } catch (_) {
      return -1;
    }
    if (bytes == null) return null;

    try {
      final root = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      if (root['app'] != 'NodeFlow') return -1;

      var count = 0;
      for (final item in root['saves'] as List) {
        final m = Map<String, dynamic>.from(item as Map);
        final diagram = Map<String, dynamic>.from(m['diagram'] as Map);
        final images = Map<String, dynamic>.from((m['images'] ?? {}) as Map);

        // Возвращаем картинки на телефон и подставляем новые пути
        final blocks = <Map<String, dynamic>>[];
        for (final raw in diagram['blocks'] as List) {
          final b = Map<String, dynamic>.from(raw as Map);
          final encoded = images['${b['id']}'] as String?;
          b['image'] = encoded == null ? null : await saveImageFromBase64(encoded);
          blocks.add(b);
        }
        diagram['blocks'] = blocks;

        final name = (m['name'] as String?) ?? 'NodeFlow';
        await Storage.addSave(name, DiagramData.fromJson(diagram));
        count++;
      }
      return count;
    } catch (_) {
      return -1;
    }
  }
}
