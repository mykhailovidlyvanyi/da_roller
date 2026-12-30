//lib/widgets/battle_map/battle_map_token_view.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/theme/app_colors.dart';

// What a token does in an action.
enum BattleMapTokenMark {
  // The NPC the dice roll for.
  roller(Icons.casino, AppColors.foreground),

  // The one it acts against, or the main target of a spell being cast.
  target(Icons.gps_fixed, AppColors.mapTarget),

  // Whoever else that spell works on.
  secondaryTarget(Icons.gps_fixed, AppColors.mapSecondaryTarget);

  final IconData icon;
  final Color color;

  const BattleMapTokenMark(this.icon, this.color);

  // Null for a token that takes no part. A hero never rolls here: their
  // player does.
  static BattleMapTokenMark? of(
    BattleMapToken token, {
    required String? activeTokenId,
    required String? targetTokenId,
  }) {
    if (token.id == targetTokenId) return target;

    return token.id == activeTokenId && token.kind == BattleMapTokenKind.npc
        ? roller
        : null;
  }
}

// A coloured circle with the initials of the hero or the NPC. The active
// one has a glowing ring. A token with Health of its own, see BattleMapToken,
// shows it as a bar along the bottom of the circle, with [showsHealth] only:
// the game master sees it, the players do not. A
// defeated one is grey and crossed out for everyone. A flag for everyone too tells of one
// on the side it does not have by default, in the colour of the side it is on. A cloud
// marks a spirit.
class BattleMapTokenView extends StatelessWidget {
  final BattleMapToken token;
  final double size;
  final bool isActive;
  final bool showsHealth;

  // Of the ring of the active token.
  final Color activeColor;

  // The place of a token among the targets of a spell, 2 for the first one
  // after the active token, shown in a badge. Null shows none.
  final int? targetNumber;

  // Whether a spell lasts on it, which a star in the other corner tells.
  final bool hasSpells;

  // Shown in the same badge when there is no number.
  final BattleMapTokenMark? mark;

  const BattleMapTokenView({
    super.key,
    required this.token,
    this.size = 44,
    this.isActive = false,
    this.showsHealth = false,
    this.activeColor = AppColors.mapActive,
    this.targetNumber,
    this.hasSpells = false,
    this.mark,
  });

  static Color colorOf(BattleMapToken token) => switch (token.kind) {
    _ when token.isDefeated => AppColors.mapDefeated,
    BattleMapTokenKind.hero =>
      AppColors.mapHeroes[(token.number - 1) % AppColors.mapHeroes.length],
    BattleMapTokenKind.npc => AppColors.mapNpc,
  };

  // How the game master sees the active token, on the map and in the list.
  static Color gmActiveColorOf(BattleMapTokenKind kind) => switch (kind) {
    BattleMapTokenKind.hero => AppColors.mapActiveHero,
    BattleMapTokenKind.npc => AppColors.mapActiveNpc,
  };

  static Color sideColorOf(BattleMapSide side) => switch (side) {
    BattleMapSide.players => AppColors.success,
    BattleMapSide.enemies => AppColors.error,
  };

  // "Grey Warden" is GW, the second "Genlock" is G2.
  static String initialsOf(BattleMapToken token) {
    final letters = token.name
        .split(RegExp(r'\s+'))
        // "(spirit)" is not a part of the name.
        .where((word) => word.isNotEmpty && !word.startsWith('('))
        .map((word) => word.characters.first.toUpperCase());

    if (token.kind == BattleMapTokenKind.npc && token.number > 1) {
      return '${letters.take(1).join()}${token.number}';
    }
    return letters.take(2).join();
  }

  @override
  Widget build(BuildContext context) {
    final circle = token.isDefeated ? _crossedOut(_circle()) : _circle();
    final health = token.health;
    final maxHealth = token.maxHealth;
    final showsBar =
        showsHealth && health != null && maxHealth != null && maxHealth > 0;
    final number = targetNumber;
    final mark = this.mark;
    if (!showsBar &&
        !hasSpells &&
        !token.isOnOtherSide &&
        !token.isSpirit &&
        number == null &&
        mark == null) {
      return circle;
    }

    final barHeight = size * 0.12;
    final badge = size * 0.42;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        circle,
        if (hasSpells)
          Positioned(
            key: ValueKey('token-spells-${token.id}'),
            left: -badge * 0.25,
            top: -badge * 0.25,
            width: badge,
            height: badge,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background,
              ),
              child: Icon(
                Icons.auto_awesome,
                size: badge * 0.75,
                color: AppColors.mana,
              ),
            ),
          ),
        if (token.isSpirit)
          Positioned(
            key: ValueKey('token-spirit-${token.id}'),
            left: -badge * 0.25,
            // Above the bar of Health.
            bottom: barHeight / 2,
            width: badge,
            height: badge,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background,
              ),
              child: Icon(
                Icons.cloud,
                size: badge * 0.8,
                color: AppColors.mana,
              ),
            ),
          ),
        if (token.isOnOtherSide)
          Positioned(
            key: ValueKey('token-side-${token.id}'),
            right: -badge * 0.25,
            // Above the bar of Health.
            bottom: barHeight / 2,
            width: badge,
            height: badge,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background,
              ),
              child: Icon(
                Icons.flag,
                size: badge * 0.8,
                color: sideColorOf(token.side),
              ),
            ),
          ),
        if (number != null)
          Positioned(
            key: ValueKey('token-target-number-${token.id}'),
            right: -badge * 0.25,
            top: -badge * 0.25,
            width: badge,
            height: badge,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mapActive,
                border: Border.all(color: AppColors.background, width: 1.5),
              ),
              child: FittedBox(
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: badge * 0.6,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        if (number == null && mark != null)
          Positioned(
            key: ValueKey('token-${mark.name}-${token.id}'),
            right: -badge * 0.25,
            top: -badge * 0.25,
            width: badge,
            height: badge,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background,
              ),
              child: Icon(mark.icon, size: badge * 0.85, color: mark.color),
            ),
          ),
        if (showsBar)
          Positioned(
            left: size * 0.12,
            right: size * 0.12,
            bottom: -barHeight / 2,
            height: barHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(barHeight / 2),
              child: LinearProgressIndicator(
                key: ValueKey('token-health-${token.id}'),
                value: (health / maxHealth).clamp(0.0, 1.0),
                color: AppColors.health,
                backgroundColor: AppColors.background,
              ),
            ),
          ),
      ],
    );
  }

  Widget _crossedOut(Widget circle) => Stack(
    children: [
      circle,
      Positioned.fill(
        child: IgnorePointer(
          child: Icon(
            Icons.close,
            key: ValueKey('token-defeated-${token.id}'),
            size: size * 0.9,
            color: AppColors.error,
          ),
        ),
      ),
    ],
  );

  Widget _circle() {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorOf(token),
        border: Border.all(
          color: isActive ? activeColor : AppColors.foreground,
          width: size * (isActive ? 0.09 : 0.045),
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.6),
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
