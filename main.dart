import 'package:material_ui/material_ui.dart';
import 'home_page.dart';
import 'models.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  runApp(MyApp(settings: settings));
}

/// Тема приложения. [pro] включает профессиональный стиль оформления.
ThemeData buildTheme(Brightness brightness, bool pro) {
  if (!pro) {
    // Классический вид
    return ThemeData(
      colorSchemeSeed: Colors.indigo,
      brightness: brightness,
      useMaterial3: true,
    );
  }

  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF4F46E5),
    brightness: brightness,
  );
  return ThemeData(colorScheme: scheme, useMaterial3: true).copyWith(
    scaffoldBackgroundColor: scheme.surface,
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AppSettings settings;

  const MyApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final pro = settings.proUi;
        return MaterialApp(
          title: 'NodeFlow',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: buildTheme(Brightness.light, pro),
          darkTheme: buildTheme(Brightness.dark, pro),
          home: HomePage(settings: settings),
        );
      },
    );
  }
}
