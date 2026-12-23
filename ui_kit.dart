import 'package:material_ui/material_ui.dart';
import 'models.dart';

/// Окно в современном стиле: значок, заголовок, содержимое и кнопки.
class AppDialog extends StatelessWidget {
  final IconData? icon;
  final String title;
  final Widget? content;
  final List<Widget> actions;
  final bool destructive; // опасное действие: значок красный

  const AppDialog({
    super.key,
    this.icon,
    required this.title,
    this.content,
    required this.actions,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!Ui.pro) {
      // Старый интерфейс: обычное окно
      return AlertDialog(title: Text(title), content: content, actions: actions);
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconBg = destructive ? scheme.errorContainer : scheme.primaryContainer;
    final iconFg =
        destructive ? scheme.onErrorContainer : scheme.onPrimaryContainer;

    return Dialog(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icon != null) ...[
                Center(
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                    child: Icon(icon, color: iconFg),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                title,
                textAlign: icon != null ? TextAlign.center : TextAlign.start,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (content != null) ...[
                const SizedBox(height: 12),
                content!,
              ],
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Стиль кнопки для опасных действий (удаление).
ButtonStyle? destructiveStyle(BuildContext context) {
  if (!Ui.pro) return null; // в старом интерфейсе кнопка обычная
  final scheme = Theme.of(context).colorScheme;
  return FilledButton.styleFrom(
    backgroundColor: scheme.error,
    foregroundColor: scheme.onError,
  );
}

/// Заголовок нижней шторки.
class SheetHeader extends StatelessWidget {
  final String title;

  const SheetHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    if (!Ui.pro) return const SizedBox.shrink(); // в старом виде заголовка нет
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}

/// Пункт выбора в шторке: значок, название, пояснение и отметка выбора.
class OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  const OptionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!Ui.pro) {
      // Старый интерфейс: обычная строка списка
      return ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: selected ? const Icon(Icons.check) : null,
        onTap: onTap,
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle, color: scheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
