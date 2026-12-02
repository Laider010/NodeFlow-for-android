import 'package:material_ui/material_ui.dart';
import 'image_service.dart';
import 'models.dart';

class BlockView extends StatelessWidget {
  final Block block;
  final bool selected;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDragStart;
  final ValueChanged<Offset> onDrag;

  const BlockView({
    required this.block,
    required this.selected,
    required this.color,
    required this.textColor,
    required this.onTap,
    required this.onLongPress,
    required this.onDragStart,
    required this.onDrag,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final path = block.imagePath;
    final hasText = block.text.isNotEmpty;
    final size = block.size;

    final label = Text(
      block.text,
      textAlign: TextAlign.center,
      maxLines: path != null ? 2 : 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: textColor, fontSize: 14),
    );

    final Widget content;
    if (path == null) {
      // Только текст
      content = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Center(child: label),
      );
    } else if (!hasText) {
      // Только картинка
      content = SizedBox.expand(child: buildImage(path));
    } else {
      // Картинка и подпись
      content = Column(
        children: [
          SizedBox(
            height: kImageH,
            width: double.infinity,
            child: buildImage(path),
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
        decoration: BoxDecoration(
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

  const ToolButton(this.icon, this.label, this.onPressed,
      {this.active = false, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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

class EditDialog extends StatefulWidget {
  final String initial;
  const EditDialog({required this.initial});

  @override
  State<EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<EditDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Текст блока'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 1,
        maxLines: 3,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('ОК'),
        ),
      ],
    );
  }
}
