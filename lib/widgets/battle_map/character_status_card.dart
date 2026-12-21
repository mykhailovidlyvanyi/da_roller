//lib/widgets/battle_map/character_status_card.dart

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/theme/app_colors.dart';

// How a character is doing, at a glance: the avatar with the name, bars of
// Health, Mana and actions, Defence and armour.
class CharacterStatusCard extends StatelessWidget {
  final String name;
  final Uint8List? avatarBytes;
  final CharacterCombat combat;

  // Without Mana its bar is hidden and the other two are taller.
  final bool hasMana;

  // How much of the turn is left.
  final TurnShares turnLeft;
  final int defence;
  final int armor;

  const CharacterStatusCard({
    super.key,
    required this.name,
    this.avatarBytes,
    required this.combat,
    required this.hasMana,
    required this.turnLeft,
    required this.defence,
    required this.armor,
  });

  CharacterStatusCard.of(Character character, {Key? key})
    : this(
        key: key,
        name: character.info.name,
        avatarBytes: character.info.avatarBytes,
        combat: character.combat,
        hasMana: character.info.isMage || character.combat.maxMana != null,
        turnLeft: CharacterStatusService.turnLeft(character),
        defence: CharacterStatusService.defence(character),
        armor: CharacterStatusService.armor(character),
      );

  static const double _height = 96;
  static const double _barWidth = 180;
  static const double _statWidth = 68;
  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      height: _height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: _height, child: _buildAvatar(l10n)),
          const SizedBox(width: _gap),
          SizedBox(
            width: _barWidth,
            child: Column(
              spacing: _gap,
              children: [
                _vitalBar(
                  key: 'status-health',
                  label: l10n.health,
                  bonusLabel: l10n.bonusHealth,
                  current: combat.currentHealth,
                  bonus: combat.bonusHealth,
                  max: combat.maxHealth,
                  color: AppColors.health,
                  bonusColor: AppColors.bonusHealth,
                ),
                if (hasMana)
                  _vitalBar(
                    key: 'status-mana',
                    label: l10n.mana,
                    bonusLabel: l10n.bonusMana,
                    current: combat.currentMana ?? 0,
                    bonus: combat.bonusMana,
                    max: combat.maxMana ?? 0,
                    color: AppColors.mana,
                    bonusColor: AppColors.bonusMana,
                  ),
                Expanded(
                  child: Tooltip(
                    message: l10n.actions,
                    child: StatusBar(
                      key: const ValueKey('status-actions'),
                      parts: [
                        (color: AppColors.majorAction, share: turnLeft.major),
                        (color: AppColors.minorAction, share: turnLeft.minor),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: _gap),
          SizedBox(
            width: _statWidth,
            child: Column(
              children: [
                _stat('status-defence', l10n.defence, defence),
                const Divider(height: 1, color: AppColors.border),
                _stat('status-armor', l10n.armor, armor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(AppLocalizations l10n) {
    final avatar = avatarBytes;
    const noAvatar = Icon(Icons.person, size: 56, color: AppColors.disabled);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (avatar == null || avatar.isEmpty)
          noAvatar
        else
          Image.memory(
            avatar,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => noAvatar,
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            color: AppColors.overlay,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              name.trim().isEmpty ? l10n.unnamedCharacter : name.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _vitalBar({
    required String key,
    required String label,
    required String bonusLabel,
    required int current,
    required int bonus,
    required int max,
    required Color color,
    required Color bonusColor,
  }) {
    final shares = CharacterStatusService.shares(
      current: current,
      bonus: bonus,
      max: max,
    );

    return Expanded(
      child: Tooltip(
        message: [
          '$label: $current/$max',
          if (bonus > 0) '$bonusLabel: $bonus',
        ].join('\n'),
        child: StatusBar(
          key: ValueKey(key),
          parts: [
            (color: color, share: shares.current),
            (color: bonusColor, share: shares.bonus),
          ],
        ),
      ),
    );
  }

  Widget _stat(String key, String label, int value) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$value',
            key: ValueKey(key),
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 18,
              height: 1.1,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(color: AppColors.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

// A bar filled from the left with [parts], each a share of it from 0 to 1. The
// rest stays black.
class StatusBar extends StatelessWidget {
  final List<({Color color, double share})> parts;

  const StatusBar({super.key, required this.parts});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.statusLost,
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final part in parts)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: constraints.maxWidth * part.share,
                color: part.color,
              ),
          ],
        ),
      ),
    );
  }
}
