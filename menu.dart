import 'package:material_ui/material_ui.dart';
import 'l10n.dart';
import 'models.dart';
import 'settings_sheet.dart';
import 'ui_kit.dart';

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
          SheetHeader(tr('menu')),
          OptionTile(
            icon: Icons.settings_outlined,
            title: tr('settings'),
            onTap: () {
              Navigator.pop(ctx);
              showSettingsSheet(context, settings);
            },
          ),
          OptionTile(
            icon: Icons.exit_to_app,
            title: tr('save_exit'),
            onTap: () {
              Navigator.pop(ctx);
              onSaveAndExit();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}
