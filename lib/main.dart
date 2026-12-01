//lib/main.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/screens/character_selection_screen.dart';

void main() {
  runApp(const DiceRollerApp());
}

class DiceRollerApp extends StatelessWidget {
  const DiceRollerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dice Roller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF181818),
      ),
      home: const CharacterSelectionScreen(),
    );
  }
}
