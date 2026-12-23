import 'package:material_ui/material_ui.dart';

/// Языки приложения.
enum AppLang { ru, en, es }

class L10n {
  /// Текущий язык (меняется в AppSettings).
  static AppLang lang = AppLang.ru;

  /// Название языка на нём самом.
  static const Map<AppLang, String> nativeNames = {
    AppLang.ru: 'Русский',
    AppLang.en: 'English',
    AppLang.es: 'Español',
  };

  /// Ключ перевода с названием языка.
  static String nameKey(AppLang l) => 'lang_${l.name}';

  /// Язык по умолчанию: язык телефона (русский или испанский), иначе английский.
  static AppLang systemDefault() {
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    if (code == 'ru') return AppLang.ru;
    if (code == 'es') return AppLang.es;
    return AppLang.en;
  }

  static const Map<String, String> _ru = {
    // общее
    'cancel': 'Отмена',
    'save': 'Сохранить',
    'close': 'Закрыть',
    // главное меню
    'new_save': 'Новое сохранение',
    'saves': 'Сохранения',
    'default_save_name': 'Схема',
    'migrated_name': 'Моя схема',
    'save_name': 'Название',
    'no_saves': 'Сохранений пока нет',
    'no_saves_hint': 'Нажми «Новое сохранение», чтобы начать',
    'edited': 'Изменено',
    'rename': 'Переименовать',
    'delete': 'Удалить',
    'delete_save_title': 'Удалить сохранение?',
    'delete_save_text':
        '«{name}» будет удалено вместе со всеми блоками. Это нельзя отменить.',
    // меню
    'menu': 'Меню',
    'settings': 'Настройки',
    'save_exit': 'Сохранить и выйти',
    'language': 'Язык',
    'lang_ru': 'Русский',
    'lang_en': 'Английский',
    'lang_es': 'Испанский',
    // настройки
    'theme': 'Тема',
    'theme_auto': 'Авто',
    'theme_light': 'Светлая',
    'theme_dark': 'Тёмная',
    'block_color': 'Цвет блоков',
    'color_from_theme': 'Цвет из темы',
    'custom_color': 'Свой цвет',
    'hue': 'Оттенок',
    'saturation': 'Насыщенность',
    'brightness': 'Яркость',
    'as_in_theme': 'Как в теме',
    'section_blocks': 'Блоки',
    'section_interface': 'Интерфейс',
    'ask_image': 'Запрашивать изображение',
    'ask_image_sub': 'При создании блока с картинкой открывать галерею',
    'old_ui': 'Включить старый интерфейс',
    'old_ui_sub': 'Прежний вид главного меню и редактора',
    // экспорт и импорт
    'data_menu': 'Экспорт и импорт',
    'export_all': 'Экспортировать все сохранения',
    'import_saves': 'Импортировать сохранения',
    'export_one': 'Экспортировать',
    'export_done': 'Файл сохранён',
    'export_failed': 'Не удалось сохранить файл',
    'nothing_to_export': 'Нет сохранений для экспорта',
    'import_done': 'Импортировано сохранений: {n}',
    'import_failed': 'Не удалось прочитать файл. Это точно файл NodeFlow?',
    // редактор
    'tool_add': 'Добавить',
    'tool_edit': 'Изменить',
    'tool_link': 'Связать',
    'tool_delete': 'Удалить',
    'reset_view': 'Сбросить вид',
    'connect_banner': 'Нажми на блок, с которым нужно соединить',
    'kind_text': 'Обычный текст',
    'kind_image': 'Изображение',
    'kind_image_sub': 'Картинку можно заменить кнопкой «Изменить»',
    'kind_both': 'Текст и изображение',
    'kind_both_sub': 'Картинка с подписью',
    'block': 'Блок',
    'hint_select_block': 'Сначала выбери блок',
    'hint_select_link': 'Сначала выбери блок, от которого вести стрелку',
    'hint_delete': 'Выбери блок. Зажми кнопку «Удалить», чтобы удалить всё',
    'hint_empty': 'Схема уже пустая',
    'delete_all': 'Удалить всё',
    'delete_all_title': 'Удалить всё?',
    'delete_all_text': 'Все блоки и стрелки будут удалены. Это нельзя отменить.',
    'edit_block': 'Изменить блок',
    'pick_gallery': 'Выбрать из галереи',
    'restore_placeholder': 'Вернуть заглушку',
    'text_label': 'Текст',
  };

  static const Map<String, String> _en = {
    // common
    'cancel': 'Cancel',
    'save': 'Save',
    'close': 'Close',
    // main menu
    'new_save': 'New save',
    'saves': 'Saves',
    'default_save_name': 'Diagram',
    'migrated_name': 'My diagram',
    'save_name': 'Name',
    'no_saves': 'No saves yet',
    'no_saves_hint': 'Tap "New save" to get started',
    'edited': 'Edited',
    'rename': 'Rename',
    'delete': 'Delete',
    'delete_save_title': 'Delete this save?',
    'delete_save_text':
        '"{name}" will be deleted together with all its blocks. This cannot be undone.',
    // menu
    'menu': 'Menu',
    'settings': 'Settings',
    'save_exit': 'Save and exit',
    'language': 'Language',
    'lang_ru': 'Russian',
    'lang_en': 'English',
    'lang_es': 'Spanish',
    // settings
    'theme': 'Theme',
    'theme_auto': 'Auto',
    'theme_light': 'Light',
    'theme_dark': 'Dark',
    'block_color': 'Block color',
    'color_from_theme': 'Theme color',
    'custom_color': 'Custom color',
    'hue': 'Hue',
    'saturation': 'Saturation',
    'brightness': 'Brightness',
    'as_in_theme': 'Reset to theme',
    'section_blocks': 'Blocks',
    'section_interface': 'Interface',
    'ask_image': 'Ask for image',
    'ask_image_sub': 'Open the gallery when creating a block with a picture',
    'old_ui': 'Use old interface',
    'old_ui_sub': 'The previous look of the main menu and editor',
    // export and import
    'data_menu': 'Export and import',
    'export_all': 'Export all saves',
    'import_saves': 'Import saves',
    'export_one': 'Export',
    'export_done': 'File saved',
    'export_failed': 'Could not save the file',
    'nothing_to_export': 'Nothing to export',
    'import_done': 'Saves imported: {n}',
    'import_failed': 'Could not read the file. Is it a NodeFlow file?',
    // editor
    'tool_add': 'Add',
    'tool_edit': 'Edit',
    'tool_link': 'Link',
    'tool_delete': 'Delete',
    'reset_view': 'Reset view',
    'connect_banner': 'Tap the block you want to connect to',
    'kind_text': 'Plain text',
    'kind_image': 'Image',
    'kind_image_sub': 'You can replace the picture with the "Edit" button',
    'kind_both': 'Text and image',
    'kind_both_sub': 'Picture with a caption',
    'block': 'Block',
    'hint_select_block': 'Select a block first',
    'hint_select_link': 'Select the block to start the arrow from',
    'hint_delete': 'Select a block. Long-press "Delete" to delete everything',
    'hint_empty': 'The diagram is already empty',
    'delete_all': 'Delete all',
    'delete_all_title': 'Delete everything?',
    'delete_all_text': 'All blocks and arrows will be deleted. This cannot be undone.',
    'edit_block': 'Edit block',
    'pick_gallery': 'Choose from gallery',
    'restore_placeholder': 'Restore placeholder',
    'text_label': 'Text',
  };

  static const Map<String, String> _es = {
    // común
    'cancel': 'Cancelar',
    'save': 'Guardar',
    'close': 'Cerrar',
    // menú principal
    'new_save': 'Nuevo guardado',
    'saves': 'Guardados',
    'default_save_name': 'Esquema',
    'migrated_name': 'Mi esquema',
    'save_name': 'Nombre',
    'no_saves': 'Aún no hay guardados',
    'no_saves_hint': 'Toca «Nuevo guardado» para empezar',
    'edited': 'Modificado',
    'rename': 'Renombrar',
    'delete': 'Eliminar',
    'delete_save_title': '¿Eliminar el guardado?',
    'delete_save_text':
        '«{name}» se eliminará junto con todos sus bloques. No se puede deshacer.',
    // menú
    'menu': 'Menú',
    'settings': 'Ajustes',
    'save_exit': 'Guardar y salir',
    'language': 'Idioma',
    'lang_ru': 'Ruso',
    'lang_en': 'Inglés',
    'lang_es': 'Español',
    // ajustes
    'theme': 'Tema',
    'theme_auto': 'Auto',
    'theme_light': 'Claro',
    'theme_dark': 'Oscuro',
    'block_color': 'Color de los bloques',
    'color_from_theme': 'Color del tema',
    'custom_color': 'Color personalizado',
    'hue': 'Tono',
    'saturation': 'Saturación',
    'brightness': 'Brillo',
    'as_in_theme': 'Como en el tema',
    'section_blocks': 'Bloques',
    'section_interface': 'Interfaz',
    'ask_image': 'Pedir imagen',
    'ask_image_sub': 'Abrir la galería al crear un bloque con imagen',
    'old_ui': 'Activar la interfaz antigua',
    'old_ui_sub': 'El aspecto anterior del menú principal y del editor',
    // exportar e importar
    'data_menu': 'Exportar e importar',
    'export_all': 'Exportar todos los guardados',
    'import_saves': 'Importar guardados',
    'export_one': 'Exportar',
    'export_done': 'Archivo guardado',
    'export_failed': 'No se pudo guardar el archivo',
    'nothing_to_export': 'No hay nada que exportar',
    'import_done': 'Guardados importados: {n}',
    'import_failed': 'No se pudo leer el archivo. ¿Es un archivo de NodeFlow?',
    // editor
    'tool_add': 'Añadir',
    'tool_edit': 'Editar',
    'tool_link': 'Unir',
    'tool_delete': 'Eliminar',
    'reset_view': 'Restablecer vista',
    'connect_banner': 'Toca el bloque con el que quieres conectar',
    'kind_text': 'Texto simple',
    'kind_image': 'Imagen',
    'kind_image_sub': 'Puedes cambiar la imagen con el botón «Editar»',
    'kind_both': 'Texto e imagen',
    'kind_both_sub': 'Imagen con pie de texto',
    'block': 'Bloque',
    'hint_select_block': 'Primero selecciona un bloque',
    'hint_select_link': 'Primero selecciona el bloque del que saldrá la flecha',
    'hint_delete': 'Selecciona un bloque. Mantén pulsado «Eliminar» para borrar todo',
    'hint_empty': 'El esquema ya está vacío',
    'delete_all': 'Eliminar todo',
    'delete_all_title': '¿Eliminar todo?',
    'delete_all_text': 'Se eliminarán todos los bloques y flechas. No se puede deshacer.',
    'edit_block': 'Editar bloque',
    'pick_gallery': 'Elegir de la galería',
    'restore_placeholder': 'Restaurar imagen de muestra',
    'text_label': 'Texto',
  };

  static String t(String key, [Map<String, String>? args]) {
    final map = switch (lang) {
      AppLang.ru => _ru,
      AppLang.en => _en,
      AppLang.es => _es,
    };
    var s = map[key] ?? _en[key] ?? key;
    if (args != null) {
      args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    }
    return s;
  }
}

/// Короткая запись: tr('ключ').
String tr(String key, [Map<String, String>? args]) => L10n.t(key, args);
