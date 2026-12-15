//lib/main.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/controllers/user_preferences_controller.dart';
import 'package:da_roller/data/app_languages.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/screens/character_selection_screen.dart';
import 'package:da_roller/screens/dm_screen.dart';

void main() {
  runApp(const DiceRollerApp());
}

class DiceRollerApp extends StatefulWidget {
  // Tests pass their own controller; the app creates one otherwise.
  final UserPreferencesController? preferences;

  const DiceRollerApp({super.key, this.preferences});

  @override
  State<DiceRollerApp> createState() => _DiceRollerAppState();
}

class _DiceRollerAppState extends State<DiceRollerApp> {
  late final UserPreferencesController _preferences;
  late final bool _ownsPreferences;

  @override
  void initState() {
    super.initState();

    _ownsPreferences = widget.preferences == null;
    _preferences = widget.preferences ?? UserPreferencesController();
    _preferences.load();
  }

  @override
  void dispose() {
    if (_ownsPreferences) _preferences.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UserPreferencesScope(
      controller: _preferences,
      child: ListenableBuilder(
        listenable: _preferences,
        builder: (context, _) {
          return MaterialApp(
            onGenerateTitle: (context) => context.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              scaffoldBackgroundColor: AppColors.background,
            ),
            // Null follows the device language.
            locale: _preferences.locale,
            supportedLocales: appSupportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const CharacterSelectionScreen(),
            // Opened only by its address for now: "#/dm" on the web.
            routes: {DmScreen.routeName: (_) => const DmScreen()},
          );
        },
      ),
    );
  }
}
