import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Работа с картинками на телефоне (выбор из галереи, показ, удаление).
const bool kImagesSupported = true;

/// Открывает галерею, копирует выбранную картинку в папку приложения
/// и возвращает путь к копии. Если выбор отменён, возвращает null.
Future<String?> pickImage() async {
  try {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/images');
    if (!await dir.exists()) await dir.create(recursive: true);

    final name = '${DateTime.now().microsecondsSinceEpoch}.jpg';
    final saved = await File(picked.path).copy('${dir.path}/$name');
    return saved.path;
  } catch (_) {
    return null;
  }
}

/// Показывает картинку блока, заполняя всё доступное место.
/// Если своей картинки нет (path == null), показывается заглушка
/// под текущую тему: светлую или тёмную.
Widget buildBlockImage(BuildContext context, String? path) {
  if (path == null) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark ? 'assets/placeholder_dark.jpg' : 'assets/placeholder_light.jpg',
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) =>
          const Center(child: Icon(Icons.image_outlined)),
    );
  }
  return Image.file(
    File(path),
    fit: BoxFit.cover,
    cacheWidth: 600,
    gaplessPlayback: true,
    errorBuilder: (context, error, stack) =>
        const Center(child: Icon(Icons.broken_image_outlined)),
  );
}

/// Удаляет файл картинки, когда блок удалён.
Future<void> deleteImage(String path) async {
  try {
    await File(path).delete();
  } catch (_) {}
}

/// Читает файл картинки и возвращает его в виде текста (для экспорта).
Future<String?> readImageBase64(String path) async {
  try {
    return base64Encode(await File(path).readAsBytes());
  } catch (_) {
    return null;
  }
}

/// Сохраняет картинку из текста в папку приложения (для импорта).
/// Возвращает путь к новому файлу.
Future<String?> saveImageFromBase64(String data) async {
  try {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/images');
    if (!await dir.exists()) await dir.create(recursive: true);
    final name = '${DateTime.now().microsecondsSinceEpoch}.jpg';
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(base64Decode(data));
    return file.path;
  } catch (_) {
    return null;
  }
}
