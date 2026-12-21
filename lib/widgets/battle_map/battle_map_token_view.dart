//lib/widgets/battle_map/battle_map_token_view.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/theme/app_colors.dart';

// A coloured circle with the initials of the hero or the NPC.
class BattleMapTokenView extends StatelessWidget {
  final BattleMapToken token;
  final double size;

  const BattleMapTokenView({super.key, required this.token, this.size = 44});

  static Color colorOf(BattleMapToken token) => switch (token.kind) {
    BattleMapTokenKind.hero =>
      AppColors.mapHeroes[(token.number - 1) % AppColors.mapHeroes.length],
    BattleMapTokenKind.npc => AppColors.mapNpc,
  };

  // "Grey Warden" is GW, the second "Genlock" is G2.
  static String initialsOf(BattleMapToken token) {
    final letters = token.name
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => word.characters.first.toUpperCase());

    if (token.kind == BattleMapTokenKind.npc && token.number > 1) {
      return '${letters.take(1).join()}${token.number}';
    }
    return letters.take(2).join();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorOf(token),
        border: Border.all(color: AppColors.foreground, width: size * 0.045),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          initialsOf(token),
          style: TextStyle(
            color: AppColors.foreground,
            fontSize: size * 0.38,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
