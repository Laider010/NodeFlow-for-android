import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'field_painter.dart';
import 'image_service.dart';
import 'l10n.dart';
import 'menu.dart';
import 'models.dart';
import 'storage.dart';
import 'ui_kit.dart';
import 'widgets.dart';

class DiagramPage extends StatefulWidget {
  final AppSettings settings;
  final SaveInfo save; // какое сохранение открыто
  final DiagramData initial;
  const DiagramPage({
    super.key,
    required this.settings,
    required this.save,
    required this.initial,
  });

  @override
  State<DiagramPage> createState() => _DiagramPageState();
}

class _DiagramPageState extends State<DiagramPage>
    with WidgetsBindingObserver {
  late final List<Block> _blocks = List.of(widget.initial.blocks);
  late final List<Link> _links = List.of(widget.initial.links);
  late int _nextId = widget.initial.nextId;
  int? _selectedId;
  bool _connecting = false;

  // Вид: масштаб и сдвиг поля
  late double _scale = widget.initial.scale;
  late Offset _offset = widget.initial.offset;
  Size _viewSize = Size.zero;

  // Автосохранение
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveTimer?.cancel();
    _saveNow();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Сворачивание или закрытие приложения: сохраняем сразу
    if (state != AppLifecycleState.resumed) {
      _saveTimer?.cancel();
      _saveNow();
    }
  }

  // Любое изменение экрана запускает отложенное сохранение
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _saveNow);
  }

  Future<void> _saveNow() {
    return Storage.saveDiagram(
      widget.save.id,
      DiagramData(
        blocks: _blocks,
        links: _links,
        nextId: _nextId,
        scale: _scale,
        offset: _offset,
      ),
    );
  }

  // Отслеживание пальцев для жестов двумя пальцами
  final Map<int, Offset> _pointers = {};
  double _baseDist = 1;
  double _baseScale = 1;
  Offset _baseSceneFocal = Offset.zero;

  Block? get _selected {
    for (final b in _blocks) {
      if (b.id == _selectedId) return b;
    }
    return null;
  }

  // ---------- Жесты двумя пальцами ----------

  void _resetBaseline() {
    if (_pointers.length < 2) return;
    final pts = _pointers.values.take(2).toList();
    final focal = (pts[0] + pts[1]) / 2;
    _baseDist = math.max((pts[0] - pts[1]).distance, 1);
    _baseScale = _scale;
    _baseSceneFocal = (focal - _offset) / _scale;
  }

  void _onPointerDown(PointerDownEvent e) {
    _pointers[e.pointer] = e.localPosition;
    _resetBaseline();
  }

  void _onPointerMove(PointerMoveEvent e) {
    _pointers[e.pointer] = e.localPosition;
    if (_pointers.length < 2) return;
    final pts = _pointers.values.take(2).toList();
    final focal = (pts[0] + pts[1]) / 2;
    final dist = (pts[0] - pts[1]).distance;
    final newScale =
        (_baseScale * dist / _baseDist).clamp(kMinScale, kMaxScale).toDouble();
    setState(() {
      _scale = newScale;
      _offset = focal - _baseSceneFocal * newScale;
    });
  }

  void _onPointerEnd(PointerEvent e) {
    _pointers.remove(e.pointer);
    _resetBaseline();
  }

  void _resetView() {
    setState(() {
      _scale = 1.0;
      _offset = Offset.zero;
    });
  }

  // ---------- Действия ----------

  Future<void> _addBlock() async {
    final kind = await showModalBottomSheet<BlockKind>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (ctx) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(tr('tool_add')),
            OptionTile(
              icon: Icons.text_fields,
              title: tr('kind_text'),
              onTap: () => Navigator.pop(ctx, BlockKind.text),
            ),
            OptionTile(
              icon: Icons.image_outlined,
              title: tr('kind_image'),
              subtitle: tr('kind_image_sub'),
              onTap: () => Navigator.pop(ctx, BlockKind.image),
            ),
            OptionTile(
              icon: Icons.photo_library_outlined,
              title: tr('kind_both'),
              subtitle: tr('kind_both_sub'),
              onTap: () => Navigator.pop(ctx, BlockKind.both),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;

    // Если включено «Запрашивать изображение», открываем галерею.
    // Иначе ставится картинка-заглушка. Текст «Блок N» ставится автоматически.
    String? imagePath;
    if (kind != BlockKind.text && widget.settings.askImage) {
      imagePath = await pickImage();
      // Выбор отменён: блок не создаём
      if (imagePath == null || !mounted) return;
    }

    final id = _nextId++;
    final block = Block(
      id,
      Offset.zero,
      kind == BlockKind.image ? '' : '${tr('block')} $id',
      kind: kind,
      imagePath: imagePath,
    );
    final center =
        (Offset(_viewSize.width / 2, _viewSize.height / 2) - _offset) / _scale;
    final n = _blocks.length % 5;
    block.pos = center -
        Offset(block.size.width / 2, block.size.height / 2) +
        Offset(n * 16.0, n * 16.0);

    setState(() {
      _blocks.add(block);
      _selectedId = block.id;
      _connecting = false;
    });
  }

  Future<void> _editSelected() async {
    final block = _selected;
    if (block == null) {
      _hint(tr('hint_select_block'));
      return;
    }
    final hasImage = block.kind != BlockKind.text;
    final hasText = block.kind != BlockKind.image;

    final result = await showDialog<BlockEditResult>(
      context: context,
      builder: (_) => BlockEditDialog(
        initialText: block.text,
        initialImagePath: block.imagePath,
        showText: hasText,
        showImage: hasImage,
      ),
    );
    if (result == null || !mounted) return;

    final oldPath = block.imagePath;
    setState(() {
      // Текст не может быть пустым
      if (hasText && result.text.isNotEmpty) block.text = result.text;
      if (hasImage) block.imagePath = result.imagePath;
    });
    // Старую свою картинку удаляем, если её заменили
    if (hasImage && oldPath != null && oldPath != result.imagePath) {
      deleteImage(oldPath);
    }
  }

  void _startConnect() {
    if (_selected == null) {
      _hint(tr('hint_select_link'));
      return;
    }
    setState(() => _connecting = !_connecting);
  }

  void _deleteSelected() {
    final block = _selected;
    if (block == null) {
      _hint(tr('hint_delete'));
      return;
    }
    final path = block.imagePath;
    if (path != null) deleteImage(path);
    setState(() {
      _blocks.removeWhere((b) => b.id == block.id);
      _links.removeWhere((l) => l.from == block.id || l.to == block.id);
      _selectedId = null;
      _connecting = false;
    });
  }

  Future<void> _confirmDeleteAll() async {
    if (_blocks.isEmpty) {
      _hint(tr('hint_empty'));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AppDialog(
        icon: Icons.delete_outline,
        destructive: true,
        title: tr('delete_all_title'),
        content: Text(tr('delete_all_text'), textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('cancel')),
          ),
          FilledButton(
            style: destructiveStyle(ctx),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('delete_all')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    for (final b in _blocks) {
      final path = b.imagePath;
      if (path != null) deleteImage(path);
    }
    setState(() {
      _blocks.clear();
      _links.clear();
      _selectedId = null;
      _connecting = false;
    });
  }

  void _openMenu() {
    showAppMenu(
      context,
      settings: widget.settings,
      onSaveAndExit: _saveAndExit,
    );
  }

  /// «Сохранить и выйти»: сохраняем схему и возвращаемся в главное меню.
  Future<void> _saveAndExit() async {
    _saveTimer?.cancel();
    await _saveNow();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _onBlockTap(Block block) {
    if (_connecting && _selectedId != null && _selectedId != block.id) {
      final from = _selectedId!;
      final existing = _links.indexWhere(
        (l) =>
            (l.from == from && l.to == block.id) ||
            (l.from == block.id && l.to == from),
      );
      setState(() {
        if (existing >= 0) {
          _links.removeAt(existing);
        } else {
          _links.add(Link(from, block.id));
        }
        _connecting = false;
        _selectedId = block.id;
      });
    } else {
      setState(() {
        _connecting = false;
        _selectedId = block.id;
      });
    }
  }

  void _hint(String text) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // ---------- Интерфейс ----------

  List<Widget> _toolButtons(bool pro) => [
        ToolButton(
          Icons.add_box_outlined,
          tr('tool_add'),
          _addBlock,
          pro: pro,
        ),
        ToolButton(
          Icons.edit_outlined,
          tr('tool_edit'),
          _editSelected,
          pro: pro,
        ),
        ToolButton(
          Icons.arrow_right_alt,
          tr('tool_link'),
          _startConnect,
          active: _connecting,
          pro: pro,
        ),
        ToolButton(
          Icons.delete_outline,
          tr('tool_delete'),
          _deleteSelected,
          onLongPress: _confirmDeleteAll,
          pro: pro,
        ),
        ToolButton(Icons.menu, tr('menu'), _openMenu, pro: pro),
      ];

  Widget _buildCanvas(
    ColorScheme scheme,
    Color blockColor,
    Color textColor,
    bool pro,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _viewSize = constraints.biggest;
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerEnd,
          onPointerCancel: _onPointerEnd,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() {
                    _selectedId = null;
                    _connecting = false;
                  }),
                  child: Container(
                    color: pro ? proCanvasColor(scheme) : scheme.surface,
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    painter: FieldPainter(
                      blocks: _blocks,
                      links: _links,
                      linkColor: pro ? scheme.outline : scheme.onSurfaceVariant,
                      gridColor: pro
                          ? scheme.outlineVariant.withAlpha(130)
                          : scheme.outlineVariant,
                      scale: _scale,
                      offset: _offset,
                      pro: pro,
                    ),
                  ),
                ),
                for (final b in _blocks)
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Transform(
                      transform: Matrix4.translationValues(
                            _offset.dx + b.pos.dx * _scale,
                            _offset.dy + b.pos.dy * _scale,
                            0,
                          ) *
                          Matrix4.diagonal3Values(_scale, _scale, 1),
                      child: BlockView(
                        block: b,
                        selected: b.id == _selectedId,
                        color: blockColor,
                        textColor: textColor,
                        pro: pro,
                        onTap: () => _onBlockTap(b),
                        onLongPress: () {
                          if (_pointers.length >= 2) return;
                          setState(() => _selectedId = b.id);
                          _editSelected();
                        },
                        onDragStart: () {
                          if (_pointers.length >= 2) return;
                          setState(() {
                            _selectedId = b.id;
                            _connecting = false;
                          });
                        },
                        onDrag: (delta) {
                          // Два пальца двигают поле, а не блок
                          if (_pointers.length >= 2) return;
                          // delta уже в координатах поля (блок внутри Transform),
                          // поэтому делить на масштаб не нужно
                          setState(() => b.pos += delta);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final pro = widget.settings.proUi;

    // Цвета блоков: свой цвет, иначе цвет выбранного стиля
    final custom = widget.settings.blockColor;
    final Color blockColor;
    final Color textColor;
    if (custom != null) {
      blockColor = custom;
      textColor = onColor(custom);
    } else if (pro) {
      blockColor = proBlockColor(scheme);
      textColor = scheme.onSurface;
    } else {
      blockColor = scheme.primaryContainer;
      textColor = scheme.onPrimaryContainer;
    }

    final canvas = _buildCanvas(scheme, blockColor, textColor, pro);
    final buttons = _toolButtons(pro);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        _saveTimer?.cancel();
        await _saveNow();
        if (mounted) Navigator.of(context).pop();
      },
      child: pro
          ? _proScaffold(scheme, landscape, canvas, buttons)
          : _classicScaffold(scheme, landscape, canvas, buttons),
    );
  }

  /// Профессиональный вид: поле на весь экран, панель плавает поверх.
  Widget _proScaffold(
    ColorScheme scheme,
    bool landscape,
    Widget canvas,
    List<Widget> buttons,
  ) {
    final theme = Theme.of(context);

    final bar = Material(
      elevation: 4,
      shadowColor: Colors.black54,
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: landscape
            ? SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final b in buttons) SizedBox(width: 66, child: b),
                  ],
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final b in buttons) SizedBox(width: 62, child: b),
                ],
              ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        title: Text(
          widget.save.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${(_scale * 100).round()}%',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: tr('reset_view'),
            icon: const Icon(Icons.center_focus_strong_outlined),
            onPressed: _resetView,
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          canvas,
          if (_connecting)
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
                child: Material(
                  elevation: 3,
                  color: scheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      tr('connect_banner'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onTertiaryContainer),
                    ),
                  ),
                ),
              ),
            ),
          Align(
            alignment: landscape ? Alignment.centerRight : Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SafeArea(child: bar),
            ),
          ),
        ],
      ),
    );
  }

  /// Классический вид: панель снизу (в альбомном режиме справа).
  Widget _classicScaffold(
    ColorScheme scheme,
    bool landscape,
    Widget canvas,
    List<Widget> buttons,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.save.name),
        actions: [
          Center(child: Text('${(_scale * 100).round()}%')),
          IconButton(
            tooltip: tr('reset_view'),
            icon: const Icon(Icons.center_focus_strong_outlined),
            onPressed: _resetView,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_connecting)
            Container(
              width: double.infinity,
              color: scheme.tertiaryContainer,
              padding: const EdgeInsets.all(8),
              child: Text(
                tr('connect_banner'),
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ),
          Expanded(
            child: landscape
                ? Row(
                    children: [
                      Expanded(child: canvas),
                      // В альбомном режиме панель справа
                      Container(
                        color: scheme.surfaceContainer,
                        child: SafeArea(
                          left: false,
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final b in buttons)
                                    SizedBox(width: 76, child: b),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : canvas,
          ),
        ],
      ),
      // В портретном режиме панель снизу
      bottomNavigationBar: landscape
          ? null
          : SafeArea(
              child: Container(
                color: scheme.surfaceContainer,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [for (final b in buttons) Expanded(child: b)],
                ),
              ),
            ),
    );
  }
}
