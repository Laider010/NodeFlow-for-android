import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

/// Всё, что нужно сохранить о схеме.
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

  /// Схема по умолчанию (при первом запуске).
  factory DiagramData.initial() => DiagramData(
        blocks: [
          Block(1, const Offset(30, 40), 'Начало'),
          Block(2, const Offset(190, 190), 'Шаг'),
        ],
        links: [Link(1, 2)],
        nextId: 3,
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
  static const _diagramKey = 'diagram_v1';
  static const _settingsKey = 'settings_v1';

  static Future<DiagramData> loadDiagram() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_diagramKey);
      if (text == null) return DiagramData.initial();
      return DiagramData.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      return DiagramData.initial();
    }
  }

  static Future<void> saveDiagram(DiagramData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_diagramKey, jsonEncode(data.toJson()));
    } catch (_) {}
  }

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
