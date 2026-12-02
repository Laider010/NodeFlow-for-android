import 'package:material_ui/material_ui.dart';
import 'storage.dart';

const double kBlockW = 140;
const double kBlockH = 64; // высота обычного текстового блока
const double kImageOnlyH = 120; // высота блока только с картинкой
const double kImageH = 100; // высота картинки в блоке «текст + картинка»
const double kCaptionH = 56; // высота подписи в блоке «текст + картинка»
const double kMinScale = 0.2;
const double kMaxScale = 3.0;

/// Цвет текста, читаемый на заданном фоне.
Color onColor(Color c) =>
    ThemeData.estimateBrightnessForColor(c) == Brightness.dark
        ? Colors.white
        : Colors.black87;

/// Настройки приложения: тема и цвет блоков (сохраняются автоматически).
class AppSettings extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Color? _blockColor; // null = цвет из темы

  ThemeMode get themeMode => _themeMode;
  Color? get blockColor => _blockColor;

  Future<void> load() async {
    final json = await Storage.loadSettings();
    if (json == null) return;
    final modeIndex = json['themeMode'] as int?;
    if (modeIndex != null && modeIndex >= 0 && modeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[modeIndex];
    }
    final colorValue = json['blockColor'] as int?;
    _blockColor = colorValue == null ? null : Color(colorValue);
    notifyListeners();
  }

  void _save() {
    Storage.saveSettings({
      'themeMode': _themeMode.index,
      'blockColor': _blockColor?.toARGB32(),
    });
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    _save();
  }

  void setBlockColor(Color? color) {
    _blockColor = color;
    notifyListeners();
    _save();
  }
}

class Block {
  final int id;
  Offset pos; // координаты на бесконечном поле
  String text;
  String? imagePath; // путь к картинке на устройстве (если есть)

  Block(this.id, this.pos, this.text, {this.imagePath});

  /// Размер блока зависит от того, есть ли в нём картинка и текст.
  Size get size {
    if (imagePath == null) return const Size(kBlockW, kBlockH);
    if (text.isEmpty) return const Size(kBlockW, kImageOnlyH);
    return const Size(kBlockW, kImageH + kCaptionH);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'x': pos.dx,
        'y': pos.dy,
        'text': text,
        'image': imagePath,
      };

  factory Block.fromJson(Map<String, dynamic> j) => Block(
        j['id'] as int,
        Offset((j['x'] as num).toDouble(), (j['y'] as num).toDouble()),
        j['text'] as String,
        imagePath: j['image'] as String?,
      );
}

class Link {
  final int from;
  final int to;
  Link(this.from, this.to);

  Map<String, dynamic> toJson() => {'from': from, 'to': to};

  factory Link.fromJson(Map<String, dynamic> j) =>
      Link(j['from'] as int, j['to'] as int);
}
