import 'package:material_ui/material_ui.dart';
import 'l10n.dart';
import 'models.dart';
import 'widgets.dart';

/// Старый вид настроек (при включённом старом интерфейсе): две вкладки.
class ClassicSettingsSheet extends StatelessWidget {
  final AppSettings settings;

  const ClassicSettingsSheet({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final defaultColor = defaultBlockColor(Theme.of(context).colorScheme, false);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: tr('theme')),
              Tab(text: tr('settings')),
            ],
          ),
          Expanded(
            child: TabBarView(
              // Переключение только нажатием на вкладку, чтобы не мешать ползункам
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _ClassicThemeTab(settings: settings, defaultColor: defaultColor),
                _ClassicSettingsTab(settings: settings),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassicThemeTab extends StatefulWidget {
  final AppSettings settings;
  final Color defaultColor;

  const _ClassicThemeTab({required this.settings, required this.defaultColor});

  @override
  State<_ClassicThemeTab> createState() => _ClassicThemeTabState();
}

class _ClassicThemeTabState extends State<_ClassicThemeTab> {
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

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(text, style: Theme.of(context).textTheme.bodySmall),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final custom = widget.settings.blockColor;
        final preview = custom ?? widget.defaultColor;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('theme'), style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(tr('theme_auto')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(tr('theme_light')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(tr('theme_dark')),
                    ),
                  ],
                  selected: {widget.settings.themeMode},
                  onSelectionChanged: (s) =>
                      widget.settings.setThemeMode(s.first),
                ),
              ),
              const SizedBox(height: 24),
              Text(tr('block_color'), style: theme.textTheme.titleSmall),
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
                  custom == null ? tr('color_from_theme') : tr('custom_color'),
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
              _label(tr('hue')),
              Slider(
                value: _hsv.hue,
                min: 0,
                max: 360,
                onChanged: (v) => _setHsv(_hsv.withHue(v)),
              ),
              _label(tr('saturation')),
              Slider(
                value: _hsv.saturation,
                onChanged: (v) => _setHsv(_hsv.withSaturation(v)),
              ),
              _label(tr('brightness')),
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
                      () => _hsv = HSVColor.fromColor(widget.defaultColor),
                    );
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: Text(tr('as_in_theme')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ClassicSettingsTab extends StatelessWidget {
  final AppSettings settings;

  const _ClassicSettingsTab({required this.settings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('language'), style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<AppLang>(
              showSelectedIcon: false,
              segments: [
                for (final lang in AppLang.values)
                  ButtonSegment(
                    value: lang,
                    label: Text(tr(L10n.nameKey(lang))),
                  ),
              ],
              selected: {settings.lang},
              onSelectionChanged: (s) => settings.setLang(s.first),
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('ask_image')),
            subtitle: Text(tr('ask_image_sub')),
            value: settings.askImage,
            onChanged: settings.setAskImage,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('old_ui')),
            subtitle: Text(tr('old_ui_sub')),
            value: settings.oldUi,
            onChanged: settings.setOldUi,
          ),
        ],
      ),
    );
  }
}
