import 'package:material_ui/material_ui.dart';
import 'diagram_page.dart';
import 'l10n.dart';
import 'models.dart';
import 'settings_sheet.dart';
import 'storage.dart';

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

  Future<String?> _askName(String title, String initial) {
    return showDialog<String>(
      context: context,
      builder: (_) => NameDialog(title: title, initial: initial),
    );
  }

  Future<void> _create() async {
    final count = (_saves?.length ?? 0) + 1;
    final name = await _askName(
      tr('new_save'),
      '${tr('default_save_name')} $count',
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
    final name = await _askName(tr('rename'), info.name);
    if (name == null || name.isEmpty || !mounted) return;
    await Storage.renameSave(info.id, name);
    _reload();
  }

  Future<void> _delete(SaveInfo info) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('delete_save_title')),
        content: Text(tr('delete_save_text', {'name': info.name})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('cancel')),
          ),
          FilledButton(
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

  String _formatDate(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    final time = '${two(d.hour)}:${two(d.minute)}';
    if (L10n.lang == AppLang.ru) {
      return '${two(d.day)}.${two(d.month)}.${d.year} $time';
    }
    return '${d.year}-${two(d.month)}-${two(d.day)} $time';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final theme = Theme.of(context);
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
              Icon(
                Icons.account_tree_outlined,
                size: 64,
                color: theme.colorScheme.outline,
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
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
        itemCount: saves.length,
        itemBuilder: (context, i) {
          final info = saves[i];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.account_tree_outlined),
              title: Text(info.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${tr('edited')}: ${_formatDate(info.updatedMs)}'),
              onTap: () => _open(info),
              trailing: PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'rename') {
                    _rename(info);
                  } else {
                    _delete(info);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'rename', child: Text(tr('rename'))),
                  PopupMenuItem(value: 'delete', child: Text(tr('delete'))),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('NodeFlow'),
        actions: [
          IconButton(
            tooltip: tr('settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showSettingsSheet(context, widget.settings),
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        // цвет кнопки меняется вместе с темой и выбранным цветом блоков
        backgroundColor: custom ?? theme.colorScheme.primaryContainer,
        foregroundColor:
            custom == null ? theme.colorScheme.onPrimaryContainer : onColor(custom),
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

  const NameDialog({super.key, required this.title, required this.initial});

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
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: tr('save_name'),
          border: const OutlineInputBorder(),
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
