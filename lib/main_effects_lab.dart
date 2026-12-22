//lib/main_effects_lab.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/screens/effects_lab_screen.dart';
import 'package:da_roller/theme/app_colors.dart';

// A trial of the effects of the battle map, apart from the app:
// flutter run --profile -t lib/main_effects_lab.dart
void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const EffectsLabScreen(),
    ),
  );
}
