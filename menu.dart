import 'package:material_ui/material_ui.dart';
import 'l10n.dart';
import 'models.dart';
import 'settings_sheet.dart';

/// Меню: «Настройки», «Сохранить и выйти» (только в редакторе) и «Язык».
void showAppMenu(
  BuildContext context, {
  required AppSettings settings,
  Future<void> Function()? onSaveAndExit,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (ctx) => SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(tr('settings')),
            onTap: () {
              Navigator.pop(ctx);
              showSettingsSheet(context, settings);
            },
          ),
          if (onSaveAndExit != null)
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: Text(tr('save_exit')),
              onTap: () {
                Navigator.pop(ctx);
                onSaveAndExit();
              },
            ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(tr('language')),
            onTap: () {
              Navigator.pop(ctx);
              showLanguageDialog(context, settings);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Выбор языка: «Русский» и «Английский».
void showLanguageDialog(BuildContext context, AppSettings settings) {
  const native = {AppLang.ru: 'Русский', AppLang.en: 'English'};

  showDialog<void>(
    context: context,
    builder: (ctx) => ListenableBuilder(
      listenable: settings,
      builder: (ctx, _) => AlertDialog(
        title: Text(tr('language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final lang in AppLang.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr(lang == AppLang.ru ? 'lang_ru' : 'lang_en')),
                // родное название, чтобы язык можно было найти, если выбран чужой
                subtitle: lang == settings.lang ? null : Text(native[lang]!),
                trailing: lang == settings.lang ? const Icon(Icons.check) : null,
                onTap: () {
                  settings.setLang(lang);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('cancel')),
          ),
        ],
      ),
    ),
  );
}
