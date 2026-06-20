import 'package:flutter/material.dart';
import 'data/local/seed_data.dart';
import 'features/tables/tables_screen.dart';

Future<void> main() async {
  // Necesario porque inicializamos la base de datos antes de runApp.
  WidgetsFlutterBinding.ensureInitialized();

  await seedInitialDataIfNeeded();

  runApp(const PiquitoWonApp());
}

class PiquitoWonApp extends StatelessWidget {
  const PiquitoWonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PiquitoWon',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const TablesScreen(),
    );
  }
}
