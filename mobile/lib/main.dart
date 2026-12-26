import 'package:flutter/material.dart';

import 'data/local/app_database.dart';
import 'state/app_controller.dart';
import 'theme/brdysch_theme.dart';
import 'ui/screens/decks_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  final controller = AppController(db: db);
  await controller.init();
  runApp(BrdyschCardsApp(controller: controller));
}

class BrdyschCardsApp extends StatelessWidget {
  const BrdyschCardsApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Brdysch Cards',
          debugShowCheckedModeBanner: false,
          theme: buildBrdyschTheme(Brightness.light),
          darkTheme: buildBrdyschTheme(Brightness.dark),
          themeMode: controller.themeMode,
          home: DecksScreen(controller: controller),
        );
      },
    );
  }
}
