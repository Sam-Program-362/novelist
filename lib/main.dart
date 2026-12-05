import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/novel.dart';
import 'models/scene.dart';
import 'models/text_block.dart';
import 'models/app_settings.dart';
import 'providers/novel_provider.dart';
import 'screens/novel_list_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(NovelAdapter());
  Hive.registerAdapter(SceneAdapter());
  Hive.registerAdapter(TextBlockAdapter());
  Hive.registerAdapter(AppSettingsAdapter());
  Hive.registerAdapter(ColorDataAdapter());
  await Hive.openBox<Novel>('novels');
  await Hive.openBox<AppSettings>('settings');

  runApp(const NovelistApp());
}

class NovelistApp extends StatelessWidget {
  const NovelistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NovelProvider(),
      child: MaterialApp(
        title: 'Novelist',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6200EE),
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6200EE),
            brightness: Brightness.dark,
          ),
        ),
        themeMode: ThemeMode.system,
        home: const NovelListScreen(),
        routes: {
          '/settings': (context) => const SettingsScreen(),
        },
      ),
    );
  }
}
