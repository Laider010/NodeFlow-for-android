import 'package:material_ui/material_ui.dart';
import 'models.dart';

class SettingsSheet extends StatefulWidget {
  final AppSettings settings;
  final Color defaultColor;

  const SettingsSheet({required this.settings, required this.defaultColor});

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late HSVColor _hsv =
      HSVColor.fromColor(widget.settings.blockColor ?? widget.defaultColor);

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

  void _setHsv(HSVColor hsv) {
    setState(() => _hsv = hsv);
    widget.settings.setBlockColor(hsv.toColor());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final custom = widget.settings.blockColor;
        final preview = custom ?? widget.defaultColor;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Настройки', style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              Text('Тема', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('Авто')),
                    ButtonSegment(
                        value: ThemeMode.light, label: Text('Светлая')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Тёмная')),
                  ],
                  selected: {widget.settings.themeMode},
                  onSelectionChanged: (s) =>
                      widget.settings.setThemeMode(s.first),
                ),
              ),
              const SizedBox(height: 24),
              Text('Цвет блоков', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: preview,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Text(
                  custom == null ? 'Цвет из темы' : 'Свой цвет',
                  style: TextStyle(color: onColor(preview)),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final c in _presets)
                    GestureDetector(
                      onTap: () {
                        setState(() => _hsv = HSVColor.fromColor(c));
                        widget.settings.setBlockColor(c);
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: custom == c
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                            width: custom == c ? 3 : 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _label('Оттенок'),
              Slider(
                value: _hsv.hue,
                min: 0,
                max: 360,
                onChanged: (v) => _setHsv(_hsv.withHue(v)),
              ),
              _label('Насыщенность'),
              Slider(
                value: _hsv.saturation,
                onChanged: (v) => _setHsv(_hsv.withSaturation(v)),
              ),
              _label('Яркость'),
              Slider(
                value: _hsv.value,
                onChanged: (v) => _setHsv(_hsv.withValue(v)),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    widget.settings.setBlockColor(null);
                    setState(
                        () => _hsv = HSVColor.fromColor(widget.defaultColor));
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Как в теме'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(text, style: Theme.of(context).textTheme.bodySmall),
      );
}
