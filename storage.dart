import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'image_service.dart';
import 'l10n.dart';
import 'models.dart';

/// Всё, что нужно сохранить об одной схеме.
class DiagramData {
  final List<Block> blocks;
  final List<Link> links;
  final int nextId;
  final double scale;
  final Offset offset;

  DiagramData({
    required this.blocks,
    required this.links,
    required this.nextId,
    required this.scale,
    required this.offset,
  });

  /// Пустая схема (новое сохранение).
  factory DiagramData.empty() => DiagramData(
        blocks: [],
        links: [],
        nextId: 1,
        scale: 1.0,
        offset: Offset.zero,
      );

  Map<String, dynamic> toJson() => {
        'blocks': blocks.map((b) => b.toJson()).toList(),
        'links': links.map((l) => l.toJson()).toList(),
        'nextId': nextId,
        'scale': scale,
        'offsetX': offset.dx,
        'offsetY': offset.dy,
      };

  factory DiagramData.fromJson(Map<String, dynamic> j) => DiagramData(
        blocks: (j['blocks'] as List)
            .map((e) => Block.fromJson(e as Map<String, dynamic>))
            .toList(),
        links: (j['links'] as List)
            .map((e) => Link.fromJson(e as Map<String, dynamic>))
            .toList(),
        nextId: j['nextId'] as int,
        scale: (j['scale'] as num).toDouble(),
        offset: Offset(
          (j['offsetX'] as num).toDouble(),
          (j['offsetY'] as num).toDouble(),
        ),
      );
}

/// Сохранение и загрузка данных на устройстве.
class Storage {
  static const _indexKey = 'saves_v1';
  static const _legacyDiagramKey = 'diagram_v1'; // схема из старых версий
  static const _settingsKey = 'settings_v1';

  static String _diagramKey(String id) => 'diagram_$id';
  static int _seq = 0;
  static String _newId() => '${DateTime.now().microsecondsSinceEpoch}${_seq++}';
  static int _now() => DateTime.now().millisecondsSinceEpoch;

  static Future<void> _writeIndex(
    SharedPreferences prefs,
    List<SaveInfo> saves,
  ) =>
      prefs.setString(
        _indexKey,
        jsonEncode(saves.map((s) => s.toJson()).toList()),
      );

  // ---------- Список сохранений ----------

  /// Все сохранения, последние изменённые сверху.
  static Future<List<SaveInfo>> loadSaves() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_indexKey);
      if (text != null) {
        final saves = (jsonDecode(text) as List)
            .map((e) => SaveInfo.fromJson(e as Map<String, dynamic>))
            .toList();
        saves.sort((a, b) => b.updatedMs.compareTo(a.updatedMs));
        return saves;
      }

      // Старая версия хранила одну схему: превращаем её в первое сохранение
      final legacy = prefs.getString(_legacyDiagramKey);
      if (legacy != null) {
        final info = SaveInfo(
          id: _newId(),
          name: tr('migrated_name'),
          updatedMs: _now(),
        );
        await prefs.setString(_diagramKey(info.id), legacy);
        await prefs.remove(_legacyDiagramKey);
        await _writeIndex(prefs, [info]);
        return [info];
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  static Future<SaveInfo> createSave(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final saves = await loadSaves();
    final info = SaveInfo(id: _newId(), name: name, updatedMs: _now());
    await prefs.setString(
      _diagramKey(info.id),
      jsonEncode(DiagramData.empty().toJson()),
    );
    await _writeIndex(prefs, [info, ...saves]);
    return info;
  }

  /// Добавляет готовую схему как новое сохранение (используется при импорте).
  static Future<SaveInfo> addSave(String name, DiagramData data) async {
    final prefs = await SharedPreferences.getInstance();
    final saves = await loadSaves();
    final info = SaveInfo(id: _newId(), name: name, updatedMs: _now());
    await prefs.setString(_diagramKey(info.id), jsonEncode(data.toJson()));
    await _writeIndex(prefs, [info, ...saves]);
    return info;
  }

  static Future<void> renameSave(String id, String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saves = await loadSaves();
      final i = saves.indexWhere((s) => s.id == id);
      if (i < 0) return;
      saves[i].name = name;
      await _writeIndex(prefs, saves);
    } catch (_) {}
  }

  static Future<void> deleteSave(String id) async {
    try {
      final data = await loadDiagram(id);
      for (final b in data.blocks) {
        final path = b.imagePath;
        if (path != null) await deleteImage(path);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_diagramKey(id));
      final saves = await loadSaves();
      saves.removeWhere((s) => s.id == id);
      await _writeIndex(prefs, saves);
    } catch (_) {}
  }

  // ---------- Одна схема ----------

  static Future<DiagramData> loadDiagram(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_diagramKey(id));
      if (text == null) return DiagramData.empty();
      return DiagramData.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      return DiagramData.empty();
    }
  }

  static Future<void> saveDiagram(String id, DiagramData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_diagramKey(id), jsonEncode(data.toJson()));
      // обновляем время изменения в списке
      final saves = await loadSaves();
      final i = saves.indexWhere((s) => s.id == id);
      if (i >= 0) {
        saves[i].updatedMs = _now();
        await _writeIndex(prefs, saves);
      }
    } catch (_) {}
  }

  // ---------- Настройки ----------

  static Future<Map<String, dynamic>?> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_settingsKey);
      if (text == null) return null;
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveSettings(Map<String, dynamic> json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_settingsKey, jsonEncode(json));
    } catch (_) {}
  }
}
