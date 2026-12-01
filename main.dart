import 'package:material_ui/material_ui.dart';
import 'diagram_page.dart';
import 'models.dart';
import 'storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  final data = await Storage.loadDiagram();
  runApp(MyApp(settings: settings, initial: data));
}

class MyApp extends StatelessWidget {
  final AppSettings settings;
  final DiagramData initial;

  const MyApp({super.key, required this.settings, required this.initial});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Схемы',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.light,
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
          home: DiagramPage(settings: settings, initial: initial),
        );
      },
    );
  }
}
