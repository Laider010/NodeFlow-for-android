import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'classic_settings.dart';
import 'l10n.dart';
import 'models.dart';
import 'ui_kit.dart';
import 'widgets.dart';

/// Открывает настройки: новый вид или старый, в зависимости от настройки.
Future<void> showSettingsSheet(BuildContext context, AppSettings settings) {
  final height = math.min(680.0, MediaQuery.sizeOf(context).height * 0.9);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => SizedBox(
      height: height,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => settings.proUi
            ? SettingsSheet(settings: settings)
            : ClassicSettingsSheet(settings: settings),
      ),
    ),
  );
}

/// Шторка выбора языка.
void showLanguageSheet(BuildContext context, AppSettings settings) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (ctx) => ListenableBuilder(
      listenable: settings,
      builder: (ctx, _) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(tr('language')),
            for (final lang in AppLang.values)
              OptionTile(
                icon: Icons.translate,
                title: tr(L10n.nameKey(lang)),
                // название на самом языке: его легко найти, если выбран чужой
                subtitle:
                    lang == settings.lang ? null : L10n.nativeNames[lang],
                selected: lang == settings.lang,
                onTap: () {
                  settings.setLang(lang);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
  );
}

Widget _sectionTitle(BuildContext context, String text) {
  final theme = Theme.of(context);
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class SettingsSheet extends StatefulWidget {
  final AppSettings settings;

  const SettingsSheet({super.key, required this.settings});

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  int _tab = 0; // 0 = «Тема», 1 = «Настройки»

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr('settings'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: tr('close'),
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: 0,
                    icon: const Icon(Icons.palette_outlined),
                    label: Text(tr('theme')),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: const Icon(Icons.tune),
                    label: Text(tr('settings')),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _tab == 0
                ? ThemeTab(settings: widget.settings)
                : SettingsTab(settings: widget.settings),
          ),
        ],
      ),
    );
  }
}

// ======================= Часть «Тема» =======================

class ThemeTab extends StatefulWidget {
  final AppSettings settings;

  const ThemeTab({super.key, required this.settings});

  @override
  State<ThemeTab> createState() => _ThemeTabState();
}

class _ThemeTabState extends State<ThemeTab> {
  HSVColor? _hsv;
  bool _showCustom = false; // раскрыты ли ползунки своего цвета

  static const List<Color> _presets = [
    Color(0xFF90CAF9),
    Color(0xFF80CBC4),
    Color(0xFFA5D6A7),
    Color(0xFFFFE082),
    Color(0xFFFFAB91),
    Color(0xFFF48FB1),
    Color(0xFFCE93D8),
    Color(0xFFB0BEC5),
  ];

  void _apply(HSVColor hsv) {
    setState(() => _hsv = hsv);
    widget.settings.setBlockColor(hsv.toColor());
  }

  Widget _sliderRow(
    String label,
    double value,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Slider(value: value, min: 0, max: max, onChanged: onChanged),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = widget.settings;

    final custom = settings.blockColor;
    final defaultColor = defaultBlockColor(scheme, settings.proUi);
    final preview = custom ?? defaultColor;
    final hsv = _hsv ?? HSVColor.fromColor(preview);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(context, tr('theme')),
          Row(
            children: [
              Expanded(
                child: _ThemeCard(
                  mode: ThemeMode.system,
                  label: tr('theme_auto'),
                  selected: settings.themeMode == ThemeMode.system,
                  onTap: () => settings.setThemeMode(ThemeMode.system),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ThemeCard(
                  mode: ThemeMode.light,
                  label: tr('theme_light'),
                  selected: settings.themeMode == ThemeMode.light,
                  onTap: () => settings.setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ThemeCard(
                  mode: ThemeMode.dark,
                  label: tr('theme_dark'),
                  selected: settings.themeMode == ThemeMode.dark,
                  onTap: () => settings.setThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _sectionTitle(context, tr('block_color')),
          Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: preview,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Text(
              custom == null ? tr('color_from_theme') : tr('custom_color'),
              style: TextStyle(
                color: onColor(preview),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              // цвет из темы
              _Swatch(
                color: defaultColor,
                selected: custom == null,
                onTap: () {
                  settings.setBlockColor(null);
                  setState(() {
                    _hsv = null;
                    _showCustom = false;
                  });
                },
                child: Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: onColor(defaultColor),
                ),
              ),
              for (final c in _presets)
                _Swatch(
                  color: c,
                  selected: custom == c,
                  onTap: () {
                    settings.setBlockColor(c);
                    setState(() {
                      _hsv = HSVColor.fromColor(c);
                      _showCustom = false;
                    });
                  },
                ),
              // свой цвет
              _Swatch(
                gradient: const SweepGradient(
                  colors: [
                    Color(0xFFFF5252),
                    Color(0xFFFFEB3B),
                    Color(0xFF69F0AE),
                    Color(0xFF40C4FF),
                    Color(0xFF7C4DFF),
                    Color(0xFFFF4081),
                    Color(0xFFFF5252),
                  ],
                ),
                selected: _showCustom,
                onTap: () => setState(() => _showCustom = !_showCustom),
                child: const Icon(Icons.colorize, size: 18, color: Colors.white),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: _showCustom
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      children: [
                        _sliderRow(
                          tr('hue'),
                          hsv.hue,
                          360,
                          (v) => _apply(hsv.withHue(v)),
                        ),
                        _sliderRow(
                          tr('saturation'),
                          hsv.saturation,
                          1,
                          (v) => _apply(hsv.withSaturation(v)),
                        ),
                        _sliderRow(
                          tr('brightness'),
                          hsv.value,
                          1,
                          (v) => _apply(hsv.withValue(v)),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Карточка выбора темы с мини-превью.
class _ThemeCard extends StatelessWidget {
  final ThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _lightBg = Color(0xFFF6F4FB);
  static const _lightFg = Color(0xFF1B1B1F);
  static const _lightAccent = Color(0xFFDDE1FF);
  static const _darkBg = Color(0xFF1C1B22);
  static const _darkFg = Color(0xFFE5E1E9);
  static const _darkAccent = Color(0xFF3B4170);

  Widget _mini(Color bg, Color fg, Color accent) {
    Widget bar(double width) => Container(
          height: 6,
          width: width,
          decoration: BoxDecoration(
            color: fg.withAlpha(100),
            borderRadius: BorderRadius.circular(3),
          ),
        );

    return Container(
      color: bg,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(26),
          const SizedBox(height: 8),
          Container(
            height: 20,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 6),
          bar(36),
        ],
      ),
    );
  }

  Widget _preview() {
    switch (mode) {
      case ThemeMode.light:
        return _mini(_lightBg, _lightFg, _lightAccent);
      case ThemeMode.dark:
        return _mini(_darkBg, _darkFg, _darkAccent);
      case ThemeMode.system:
        return Row(
          children: [
            Expanded(child: _mini(_lightBg, _lightFg, _lightAccent)),
            Expanded(child: _mini(_darkBg, _darkFg, _darkAccent)),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 84,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2.5 : 1,
              ),
            ),
            child: _preview(),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Icons.check_circle, size: 16, color: scheme.primary),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? scheme.primary : scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Кружок выбора цвета.
class _Swatch extends StatelessWidget {
  final Color? color;
  final Gradient? gradient;
  final bool selected;
  final Widget? child;
  final VoidCallback onTap;

  const _Swatch({
    this.color,
    this.gradient,
    required this.selected,
    this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        padding: EdgeInsets.all(selected ? 3 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: selected ? Border.all(color: scheme.primary, width: 2.5) : null,
        ),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            gradient: gradient,
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

// ======================= Часть «Настройки» =======================

class SettingsTab extends StatelessWidget {
  final AppSettings settings;

  const SettingsTab({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const tilePadding = EdgeInsets.symmetric(horizontal: 16, vertical: 4);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(context, tr('language')),
          _GroupCard(
            children: [
              ListTile(
                contentPadding: tilePadding,
                leading: const _IconBox(Icons.language),
                title: Text(tr('language')),
                subtitle: Text(tr(L10n.nameKey(settings.lang))),
                trailing: Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onTap: () => showLanguageSheet(context, settings),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionTitle(context, tr('section_blocks')),
          _GroupCard(
            children: [
              SwitchListTile(
                contentPadding: tilePadding,
                secondary: const _IconBox(Icons.image_outlined),
                title: Text(tr('ask_image')),
                subtitle: Text(tr('ask_image_sub')),
                value: settings.askImage,
                onChanged: settings.setAskImage,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionTitle(context, tr('section_interface')),
          _GroupCard(
            children: [
              SwitchListTile(
                contentPadding: tilePadding,
                secondary: const _IconBox(Icons.history),
                title: Text(tr('old_ui')),
                subtitle: Text(tr('old_ui_sub')),
                value: settings.oldUi,
                onChanged: settings.setOldUi,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final List<Widget> children;

  const _GroupCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Column(children: children),
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;

  const _IconBox(this.icon);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: scheme.onPrimaryContainer),
    );
  }
}
