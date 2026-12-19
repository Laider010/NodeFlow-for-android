import 'package:material_ui/material_ui.dart';
import 'l10n.dart';
import 'models.dart';
import 'settings_sheet.dart';

/// Меню редактора: «Настройки» и «Сохранить и выйти».
void showAppMenu(
  BuildContext context, {
  required AppSettings settings,
  required Future<void> Function() onSaveAndExit,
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
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: Text(tr('save_exit')),
            onTap: () {
              Navigator.pop(ctx);
              onSaveAndExit();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
