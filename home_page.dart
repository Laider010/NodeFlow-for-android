import 'package:material_ui/material_ui.dart';
import 'diagram_page.dart';
import 'l10n.dart';
import 'models.dart';
import 'settings_sheet.dart';
import 'storage.dart';
import 'transfer.dart';
import 'ui_kit.dart';

/// Главное меню: список сохранений.
class HomePage extends StatefulWidget {
  final AppSettings settings;
  const HomePage({super.key, required this.settings});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<SaveInfo>? _saves; // null = ещё загружается

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final saves = await Storage.loadSaves();
    if (!mounted) return;
    setState(() => _saves = saves);
  }

  Future<String?> _askName(String title, String initial, IconData icon) {
    return showDialog<String>(
      context: context,
      builder: (_) => NameDialog(title: title, initial: initial, icon: icon),
    );
  }

  Future<void> _create() async {
    final count = (_saves?.length ?? 0) + 1;
    final name = await _askName(
      tr('new_save'),
      '${tr('default_save_name')} $count',
      Icons.create_new_folder_outlined,
    );
    if (name == null || name.isEmpty || !mounted) return;
    final info = await Storage.createSave(name);
    if (!mounted) return;
    await _open(info);
  }

  Future<void> _open(SaveInfo info) async {
    final data = await Storage.loadDiagram(info.id);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DiagramPage(
          settings: widget.settings,
          save: info,
          initial: data,
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _rename(SaveInfo info) async {
    final name = await _askName(
      tr('rename'),
      info.name,
      Icons.drive_file_rename_outline,
    );
    if (name == null || name.isEmpty || !mounted) return;
    await Storage.renameSave(info.id, name);
    _reload();
  }

  Future<void> _delete(SaveInfo info) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AppDialog(
        icon: Icons.delete_outline,
        destructive: true,
        title: tr('delete_save_title'),
        content: Text(
          tr('delete_save_text', {'name': info.name}),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('cancel')),
          ),
          FilledButton(
            style: destructiveStyle(ctx),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('delete')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await Storage.deleteSave(info.id);
    _reload();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _export(List<SaveInfo> saves, String fileName) async {
    final ok = await Transfer.exportSaves(saves, fileName);
    if (!mounted) return;
    if (ok == true) {
      _snack(tr('export_done'));
    } else if (ok == null) {
      _snack(tr('export_failed'));
    }
  }

  Future<void> _exportAll() async {
    final saves = _saves ?? [];
    if (saves.isEmpty) {
      _snack(tr('nothing_to_export'));
      return;
    }
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    await _export(saves, 'nodeflow-${d.year}-${two(d.month)}-${two(d.day)}.json');
  }

  Future<void> _exportOne(SaveInfo info) =>
      _export([info], '${Transfer.safeName(info.name)}.json');

  Future<void> _import() async {
    final count = await Transfer.importSaves();
    if (!mounted || count == null) return;
    if (count < 0) {
      _snack(tr('import_failed'));
      return;
    }
    _snack(tr('import_done', {'n': '$count'}));
    _reload();
  }

  String _formatDate(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    final time = '${two(d.hour)}:${two(d.minute)}';
    switch (L10n.lang) {
      case AppLang.ru:
        return '${two(d.day)}.${two(d.month)}.${d.year} $time';
      case AppLang.es:
        return '${two(d.day)}/${two(d.month)}/${d.year} $time';
      case AppLang.en:
        return '${d.year}-${two(d.month)}-${two(d.day)} $time';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _header(ThemeData theme, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Row(
        children: [
          Text(
            tr('saves'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$count', style: theme.textTheme.labelMedium),
          ),
        ],
      ),
    );
  }

  Widget _saveCard(SaveInfo info, bool pro, ColorScheme scheme) {
    final menu = PopupMenuButton<String>(
      onSelected: (v) {
        if (v == 'rename') {
          _rename(info);
        } else if (v == 'export') {
          _exportOne(info);
        } else {
          _delete(info);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text(tr('rename'))),
        PopupMenuItem(value: 'export', child: Text(tr('export_one'))),
        PopupMenuItem(value: 'delete', child: Text(tr('delete'))),
      ],
    );
    final subtitle = Text('${tr('edited')}: ${_formatDate(info.updatedMs)}');

    if (!pro) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.account_tree_outlined),
          title: Text(info.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: subtitle,
          onTap: () => _open(info),
          trailing: menu,
        ),
      );
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.account_tree_outlined,
            color: scheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          info.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: subtitle,
        onTap: () => _open(info),
        trailing: menu,
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pro = widget.settings.proUi;
    final saves = _saves;
    final custom = widget.settings.blockColor;

    Widget body;
    if (saves == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (saves.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pro)
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(
                    Icons.account_tree_outlined,
                    size: 44,
                    color: scheme.onPrimaryContainer,
                  ),
                )
              else
                Icon(
                  Icons.account_tree_outlined,
                  size: 64,
                  color: scheme.outline,
                ),
              const SizedBox(height: 16),
              Text(tr('no_saves'), style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                tr('no_saves_hint'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    } else {
      final extra = pro ? 1 : 0; // в профессиональном виде есть заголовок списка
      body = ListView.builder(
        padding: EdgeInsets.fromLTRB(pro ? 16 : 12, pro ? 8 : 12, pro ? 16 : 12, 96),
        itemCount: saves.length + extra,
        itemBuilder: (context, i) {
          if (pro && i == 0) return _header(theme, saves.length);
          return _saveCard(saves[i - extra], pro, scheme);
        },
      );
    }

    final dataMenu = PopupMenuButton<String>(
      tooltip: tr('data_menu'),
      icon: const Icon(Icons.import_export),
      onSelected: (v) {
        if (v == 'import') {
          _import();
        } else {
          _exportAll();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'export_all', child: Text(tr('export_all'))),
        PopupMenuItem(value: 'import', child: Text(tr('import_saves'))),
      ],
    );

    final gear = IconButton(
      tooltip: tr('settings'),
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => showSettingsSheet(context, widget.settings),
    );

    final appBar = pro
        ? AppBar(
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            centerTitle: false,
            titleTextStyle: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: scheme.onSurface,
            ),
            title: const Text('NodeFlow'),
            actions: [dataMenu, gear],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                thickness: 1,
                color: scheme.outlineVariant,
              ),
            ),
          )
        : AppBar(title: const Text('NodeFlow'), actions: [dataMenu, gear]);

    return Scaffold(
      appBar: appBar,
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        // цвет кнопки меняется вместе с темой и выбранным цветом блоков
        backgroundColor: custom ?? scheme.primaryContainer,
        foregroundColor:
            custom == null ? scheme.onPrimaryContainer : onColor(custom),
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: Text(tr('new_save')),
      ),
    );
  }
}

/// Окно с одним полем: название сохранения.
class NameDialog extends StatefulWidget {
  final String title;
  final String initial;
  final IconData icon;

  const NameDialog({
    super.key,
    required this.title,
    required this.initial,
    required this.icon,
  });

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: widget.icon,
      title: widget.title,
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: tr('save_name'),
          counterText: '',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('cancel')),
        ),
        FilledButton(onPressed: _submit, child: Text(tr('save'))),
      ],
    );
  }
}
