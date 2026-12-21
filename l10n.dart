import 'package:material_ui/material_ui.dart';

/// Языки приложения.
enum AppLang { ru, en }

class L10n {
  /// Текущий язык (меняется в AppSettings).
  static AppLang lang = AppLang.ru;

  /// Язык по умолчанию: русский, если телефон на русском, иначе английский.
  static AppLang systemDefault() {
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return code == 'ru' ? AppLang.ru : AppLang.en;
  }

  static const Map<String, String> _ru = {
    // общее
    'cancel': 'Отмена',
    'save': 'Сохранить',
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
    'ask_image': 'Запрашивать изображение',
    'ask_image_sub': 'При создании блока с картинкой открывать галерею',
    'pro_ui': 'Профессиональный интерфейс',
    'pro_ui_sub': 'Карточки с мягкой тенью, плавные стрелки, плавающая панель',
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
    'ask_image': 'Ask for image',
    'ask_image_sub': 'Open the gallery when creating a block with a picture',
    'pro_ui': 'Professional interface',
    'pro_ui_sub': 'Soft-shadow cards, smooth arrows, floating toolbar',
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

  static String t(String key, [Map<String, String>? args]) {
    var s = (lang == AppLang.ru ? _ru : _en)[key] ?? key;
    if (args != null) {
      args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    }
    return s;
  }
}

/// Короткая запись: tr('ключ').
String tr(String key, [Map<String, String>? args]) => L10n.t(key, args);
