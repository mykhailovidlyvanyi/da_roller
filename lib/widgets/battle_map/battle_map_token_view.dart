//lib/widgets/battle_map/battle_map_token_view.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/theme/app_colors.dart';

// A coloured circle with the initials of the hero or the NPC. The active
// one has a glowing ring.
class BattleMapTokenView extends StatelessWidget {
  final BattleMapToken token;
  final double size;
  final bool isActive;

  const BattleMapTokenView({
    super.key,
    required this.token,
    this.size = 44,
    this.isActive = false,
  });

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
        border: Border.all(
          color: isActive ? AppColors.mapActive : AppColors.foreground,
          width: size * (isActive ? 0.09 : 0.045),
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.mapActive.withValues(alpha: 0.6),
                  blurRadius: size * 0.3,
                  spreadRadius: size * 0.05,
                ),
              ]
            : null,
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
