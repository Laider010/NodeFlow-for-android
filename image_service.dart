// Версия image_service.dart ТОЛЬКО для DartPad: картинки отключены.
import 'package:material_ui/material_ui.dart';

const bool kImagesSupported = false;

Future<String?> pickImage() async => null;

Widget buildImage(String path) =>
    const Center(child: Icon(Icons.image_not_supported_outlined));

Future<void> deleteImage(String path) async {}
