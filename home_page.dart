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
        } else {
          _delete(info);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text(tr('rename'))),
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
            actions: [gear],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                thickness: 1,
                color: scheme.outlineVariant,
              ),
            ),
          )
        : AppBar(title: const Text('NodeFlow'), actions: [gear]);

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
