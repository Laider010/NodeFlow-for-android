import 'package:material_ui/material_ui.dart';
import 'l10n.dart';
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

/// Какой интерфейс сейчас включён (нужен окнам и шторкам).
class Ui {
  static bool pro = true; // true = новый интерфейс, false = старый
}

/// Настройки приложения: тема и цвет блоков (сохраняются автоматически).
class AppSettings extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Color? _blockColor; // null = цвет из темы
  AppLang _lang = L10n.lang;
  bool _askImage = false; // спрашивать картинку при создании блока
  bool _oldUi = false; // старый интерфейс (по умолчанию выключен)

  ThemeMode get themeMode => _themeMode;
  Color? get blockColor => _blockColor;
  AppLang get lang => _lang;
  bool get askImage => _askImage;
  bool get oldUi => _oldUi;
  bool get proUi => !_oldUi; // новый вид, пока не включён старый

  Future<void> load() async {
    final json = await Storage.loadSettings();
    if (json == null) {
      // Первый запуск: язык берём с телефона
      _lang = L10n.systemDefault();
      L10n.lang = _lang;
      return;
    }
    final modeIndex = json['themeMode'] as int?;
    if (modeIndex != null && modeIndex >= 0 && modeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[modeIndex];
    }
    final colorValue = json['blockColor'] as int?;
    _blockColor = colorValue == null ? null : Color(colorValue);
    final langName = json['lang'] as String?;
    _lang = AppLang.values.firstWhere(
      (l) => l.name == langName,
      orElse: L10n.systemDefault,
    );
    L10n.lang = _lang;
    _askImage = json['askImage'] as bool? ?? false;
    _oldUi = json['oldUi'] as bool? ?? false;
    Ui.pro = !_oldUi;
    notifyListeners();
  }

  void _save() {
    Storage.saveSettings({
      'themeMode': _themeMode.index,
      'blockColor': _blockColor?.toARGB32(),
      'lang': _lang.name,
      'askImage': _askImage,
      'oldUi': _oldUi,
    });
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    _save();
  }

  void setOldUi(bool value) {
    _oldUi = value;
    Ui.pro = !value;
    notifyListeners();
    _save();
  }

  void setAskImage(bool value) {
    _askImage = value;
    notifyListeners();
    _save();
  }

  void setLang(AppLang lang) {
    _lang = lang;
    L10n.lang = lang;
    notifyListeners();
    _save();
  }

  void setBlockColor(Color? color) {
    _blockColor = color;
    notifyListeners();
    _save();
  }
}

/// Тип блока: только текст, только картинка или текст с картинкой.
enum BlockKind { text, image, both }

class Block {
  final int id;
  Offset pos; // координаты на бесконечном поле
  String text;
  final BlockKind kind;

  /// Путь к своей картинке на устройстве.
  /// Если null, у блока с картинкой показывается картинка-заглушка.
  String? imagePath;

  Block(
    this.id,
    this.pos,
    this.text, {
    this.kind = BlockKind.text,
    this.imagePath,
  });

  /// Размер блока зависит от его типа.
  Size get size {
    switch (kind) {
      case BlockKind.text:
        return const Size(kBlockW, kBlockH);
      case BlockKind.image:
        return const Size(kBlockW, kImageOnlyH);
      case BlockKind.both:
        return const Size(kBlockW, kImageH + kCaptionH);
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'x': pos.dx,
        'y': pos.dy,
        'text': text,
        'kind': kind.name,
        'image': imagePath,
      };

  factory Block.fromJson(Map<String, dynamic> j) {
    final text = j['text'] as String;
    final image = j['image'] as String?;
    final kindName = j['kind'] as String?;
    final BlockKind kind;
    if (kindName != null) {
      kind = BlockKind.values.firstWhere(
        (e) => e.name == kindName,
        orElse: () => BlockKind.text,
      );
    } else if (image != null) {
      // Схема, сохранённая старой версией приложения
      kind = text.isEmpty ? BlockKind.image : BlockKind.both;
    } else {
      kind = BlockKind.text;
    }
    return Block(
      j['id'] as int,
      Offset((j['x'] as num).toDouble(), (j['y'] as num).toDouble()),
      text,
      kind: kind,
      imagePath: image,
    );
  }
}

class Link {
  final int from;
  final int to;
  Link(this.from, this.to);

  Map<String, dynamic> toJson() => {'from': from, 'to': to};

  factory Link.fromJson(Map<String, dynamic> j) =>
      Link(j['from'] as int, j['to'] as int);
}

/// Одно сохранение (схема) в главном меню.
class SaveInfo {
  final String id;
  String name;
  int updatedMs; // время последнего изменения

  SaveInfo({required this.id, required this.name, required this.updatedMs});

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'updated': updatedMs};

  factory SaveInfo.fromJson(Map<String, dynamic> j) => SaveInfo(
        id: j['id'] as String,
        name: j['name'] as String,
        updatedMs: (j['updated'] as num).toInt(),
      );
}
