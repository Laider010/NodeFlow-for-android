import 'package:material_ui/material_ui.dart';

const double kBlockW = 140;
const double kBlockH = 64;
const double kMinScale = 0.2;
const double kMaxScale = 3.0;

/// Цвет текста, читаемый на заданном фоне.
Color onColor(Color c) =>
    ThemeData.estimateBrightnessForColor(c) == Brightness.dark
        ? Colors.white
        : Colors.black87;

/// Настройки приложения: тема и цвет блоков.
class AppSettings extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Color? _blockColor; // null = цвет из темы

  ThemeMode get themeMode => _themeMode;
  Color? get blockColor => _blockColor;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setBlockColor(Color? color) {
    _blockColor = color;
    notifyListeners();
  }
}

class Block {
  final int id;
  Offset pos; // координаты на бесконечном поле
  String text;
  Block(this.id, this.pos, this.text);
}

class Link {
  final int from;
  final int to;
  Link(this.from, this.to);
}

