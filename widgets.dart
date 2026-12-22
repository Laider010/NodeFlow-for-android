import 'package:material_ui/material_ui.dart';
import 'image_service.dart';
import 'l10n.dart';
import 'models.dart';
import 'ui_kit.dart';

/// Цвет поля в профессиональном стиле.
Color proCanvasColor(ColorScheme scheme) =>
    scheme.brightness == Brightness.light
        ? scheme.surfaceContainerLow
        : scheme.surface;

/// Цвет блока по умолчанию в профессиональном стиле.
Color proBlockColor(ColorScheme scheme) =>
    scheme.brightness == Brightness.light
        ? Colors.white
        : scheme.surfaceContainerHigh;

/// Цвет блока по умолчанию: зависит от вида интерфейса.
Color defaultBlockColor(ColorScheme scheme, bool pro) =>
    pro ? proBlockColor(scheme) : scheme.primaryContainer;

class BlockView extends StatelessWidget {
  final Block block;
  final bool selected;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDragStart;
  final ValueChanged<Offset> onDrag;
  final bool pro;

  const BlockView({
    required this.block,
    required this.selected,
    required this.color,
    required this.textColor,
    required this.onTap,
    required this.onLongPress,
    required this.onDragStart,
    required this.onDrag,
    this.pro = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kind = block.kind;
    final size = block.size;

    final label = Text(
      block.text,
      textAlign: TextAlign.center,
      maxLines: kind == BlockKind.both ? 2 : 3,
      overflow: TextOverflow.ellipsis,
      style: pro
          ? TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.25,
            )
          : TextStyle(color: textColor, fontSize: 14),
    );

    final Widget content;
    if (kind == BlockKind.text) {
      // Только текст
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Center(child: label),
      );
    } else if (kind == BlockKind.image) {
      // Только картинка
      content = SizedBox.expand(
        child: buildBlockImage(context, block.imagePath),
      );
    } else {
      // Картинка и подпись
      content = Column(
        children: [
          SizedBox(
            height: kImageH,
            width: double.infinity,
            child: buildBlockImage(context, block.imagePath),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(child: label),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      onPanStart: (_) => onDragStart(),
      onPanUpdate: (d) => onDrag(d.delta),
      child: Container(
        width: size.width,
        height: size.height,
        clipBehavior: Clip.antiAlias,
        decoration: pro
            ? BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 2 : 1,
                ),
                boxShadow: [
                  if (selected)
                    BoxShadow(
                      color: scheme.primary.withAlpha(70),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  const BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              )
            : BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 3 : 1.5,
                ),
              ),
        child: content,
      ),
    );
  }
}

class ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final bool active;
  final bool pro;

  const ToolButton(this.icon, this.label, this.onPressed,
      {this.active = false, this.onLongPress, this.pro = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (pro) {
      // Профессиональный стиль: активная кнопка подсвечивается плашкой
      final fg = active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
      return Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: active ? scheme.secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: fg),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final color = active ? scheme.primary : scheme.onSurfaceVariant;
    return InkWell(
      onTap: onPressed,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(fontSize: 12, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Результат окна «Изменить блок».
class BlockEditResult {
  final String text;
  final String? imagePath; // null = картинка-заглушка
  BlockEditResult(this.text, this.imagePath);
}

/// Окно «Изменить блок»: текст и/или картинка, в зависимости от типа блока.
class BlockEditDialog extends StatefulWidget {
  final String initialText;
  final String? initialImagePath;
  final bool showText;
  final bool showImage;

  const BlockEditDialog({
    required this.initialText,
    required this.initialImagePath,
    required this.showText,
    required this.showImage,
  });

  @override
  State<BlockEditDialog> createState() => _BlockEditDialogState();
}

class _BlockEditDialogState extends State<BlockEditDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);
  late String? _imagePath = widget.initialImagePath;
  final List<String> _picked = []; // картинки, выбранные в этом окне
  String? _savedPath;

  @override
  void dispose() {
    _controller.dispose();
    // Удаляем выбранные, но не сохранённые картинки
    for (final p in _picked) {
      if (p != _savedPath) deleteImage(p);
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final path = await pickImage();
    if (path == null || !mounted) return;
    _picked.add(path);
    setState(() => _imagePath = path);
  }

  void _save() {
    _savedPath = _imagePath;
    Navigator.pop(
      context,
      BlockEditResult(_controller.text.trim(), _imagePath),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aspect = widget.showText ? kBlockW / kImageH : kBlockW / kImageOnlyH;

    return AppDialog(
      icon: Icons.edit_outlined,
      title: tr('edit_block'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showImage) ...[
              Center(
                child: SizedBox(
                  width: 220,
                  child: AspectRatio(
                    aspectRatio: aspect,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: buildBlockImage(context, _imagePath),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _pick,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(tr('pick_gallery')),
              ),
              if (_imagePath != null)
                TextButton.icon(
                  onPressed: () => setState(() => _imagePath = null),
                  icon: const Icon(Icons.restart_alt),
                  label: Text(tr('restore_placeholder')),
                ),
              if (widget.showText) const SizedBox(height: 16),
            ],
            if (widget.showText)
              TextField(
                controller: _controller,
                autofocus: !widget.showImage,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: tr('text_label'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('cancel')),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(tr('save')),
        ),
      ],
    );
  }
}
