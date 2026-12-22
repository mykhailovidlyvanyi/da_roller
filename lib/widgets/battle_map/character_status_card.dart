//lib/widgets/battle_map/character_status_card.dart

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/services/character_status_service.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/status_bar.dart';
import 'package:da_roller/widgets/battle_map/status_frame.dart';

// How a character is doing, at a glance: the avatar with the name, bars of
// Health, Mana and actions, Defence and armour. The bars show their numbers under
// the pointer.
class CharacterStatusCard extends StatefulWidget {
  final String name;
  final Uint8List? avatarBytes;
  final CharacterCombat combat;

  // Without Mana its bar is hidden and the other two are taller.
  final bool hasMana;

  // How much of the turn is left.
  final TurnShares turnLeft;
  final TurnMeters turnMeters;
  final int defence;
  final int armor;

  const CharacterStatusCard({
    super.key,
    required this.name,
    this.avatarBytes,
    required this.combat,
    required this.hasMana,
    required this.turnLeft,
    required this.turnMeters,
    required this.defence,
    required this.armor,
  });

  // The overrides are the ratings the stat block of an NPC sets.
  CharacterStatusCard.of(
    Character character, {
    Key? key,
    String? name,
    int? speedOverride,
    int? defenceOverride,
    int? armorOverride,
  }) : this(
         key: key,
         name: name ?? character.info.name,
         avatarBytes: character.info.avatarBytes,
         combat: character.combat,
         hasMana: character.info.isMage || character.combat.maxMana != null,
         turnLeft: CharacterStatusService.turnLeft(
           character,
           speedOverride: speedOverride,
         ),
         turnMeters: CharacterStatusService.turnMeters(
           character,
           speedOverride: speedOverride,
         ),
         defence: CharacterStatusService.defence(
           character,
           override: defenceOverride,
         ),
         armor: CharacterStatusService.armor(
           character,
           override: armorOverride,
         ),
       );

  @override
  State<CharacterStatusCard> createState() => _CharacterStatusCardState();
}

class _CharacterStatusCardState extends State<CharacterStatusCard> {
  bool _showsNumbers = false;

  static const double _height = 92;
  static const double _barWidth = 190;
  static const double _statWidth = 72;
  static const double _gap = 5;

  // Below this share of the maximum the Health beats.
  static const double _lowHealth = 0.25;

  static const _engraved = [
    Shadow(color: AppColors.statusLost, offset: Offset(0, 1.5), blurRadius: 2),
  ];

  // Readable on a light plate as well as on an empty groove.
  static const _numbers = TextStyle(
    color: AppColors.foreground,
    fontSize: 13,
    height: 1.1,
    fontWeight: FontWeight.w800,
    shadows: [
      Shadow(color: AppColors.statusLost, blurRadius: 2),
      Shadow(color: AppColors.statusLost, blurRadius: 3),
      Shadow(color: AppColors.statusLost, blurRadius: 5),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _showsNumbers = true),
      onExit: (_) => setState(() => _showsNumbers = false),
      child: _buildCard(context.l10n),
    );
  }

  Widget _buildCard(AppLocalizations l10n) {
    final combat = widget.combat;

    return StatusFrame(
      child: SizedBox(
        height: _height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: _height,
              child: StatusInset(child: _buildAvatar(l10n)),
            ),
            const SizedBox(width: _gap),
            SizedBox(
              width: _barWidth,
              child: Column(
                spacing: _gap,
                children: [
                  _vitalBar(
                    key: 'status-health',
                    label: l10n.health,
                    current: combat.currentHealth,
                    bonus: combat.bonusHealth,
                    max: combat.maxHealth,
                    color: AppColors.health,
                    bonusColor: AppColors.bonusHealth,
                    flow: 0.25,
                    pulses:
                        combat.bonusHealth == 0 &&
                        combat.currentHealth < combat.maxHealth * _lowHealth,
                  ),
                  if (widget.hasMana)
                    _vitalBar(
                      key: 'status-mana',
                      label: l10n.mana,
                      current: combat.currentMana ?? 0,
                      bonus: combat.bonusMana,
                      max: combat.maxMana ?? 0,
                      color: AppColors.mana,
                      bonusColor: AppColors.bonusMana,
                      flow: 1,
                    ),
                  Expanded(child: _buildActions(l10n)),
                ],
              ),
            ),
            const SizedBox(width: _gap),
            SizedBox(
              width: _statWidth,
              child: Column(
                spacing: _gap,
                children: [
                  _stat('status-defence', l10n.defence, widget.defence),
                  _stat('status-armor', l10n.armor, widget.armor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(AppLocalizations l10n) {
    final avatar = widget.avatarBytes;
    const noAvatar = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [AppColors.frameIronLight, AppColors.frameGroove],
        ),
      ),
      child: Icon(Icons.person, size: 56, color: AppColors.frameBronze),
    );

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
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  AppColors.statusLost,
                  AppColors.statusLost.withValues(alpha: 0),
                ],
                stops: const [0.4, 1],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 3),
            child: Text(
              widget.name.trim().isEmpty
                  ? l10n.unnamedCharacter
                  : widget.name.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.frameBronzeLight,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                shadows: _engraved,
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
    required int current,
    required int bonus,
    required int max,
    required Color color,
    required Color bonusColor,
    required double flow,
    bool pulses = false,
  }) {
    final shares = CharacterStatusService.shares(
      current: current,
      bonus: bonus,
      max: max,
    );

    return Expanded(
      child: _numbered(
        label: label,
        numbers: [
          TextSpan(
            text: bonus > 0
                ? '${current + bonus}($current+$bonus)/$max'
                : '$current/$max',
          ),
        ],
        child: StatusBar.liquid(
          key: ValueKey(key),
          scale: (max + bonus).toDouble(),
          flow: flow,
          pulses: pulses,
          parts: [
            (color: color, share: shares.current),
            (color: bonusColor, share: shares.bonus),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(AppLocalizations l10n) {
    final (major: majorLeft, minor: minorLeft) = widget.turnLeft;
    final (major: majorMeters, minor: minorMeters) = widget.turnMeters;

    // The metres of an action that went on walking, 0 for any other used one.
    TextSpan left(double share, ActionMeters? meters, String whole) => TextSpan(
      text: meters != null
          ? l10n.metersLeftCount(meters.left, meters.paid)
          : share > 0
          ? whole
          : '0',
    );

    return _numbered(
      label: l10n.actions,
      numbers: [
        left(majorLeft, majorMeters, l10n.oneMajorAction),
        left(minorLeft, minorMeters, l10n.oneMinorAction),
      ],
      child: StatusBar.plates(
        key: const ValueKey('status-actions'),
        parts: [
          (color: AppColors.majorAction, share: majorLeft),
          (color: AppColors.minorAction, share: minorLeft),
        ],
      ),
    );
  }

  // A bar with its [numbers] over it: one for the whole of it, or one for each
  // of the two plates.
  Widget _numbered({
    required String label,
    required List<TextSpan> numbers,
    required Widget child,
  }) {
    final spoken = [for (final number in numbers) number.toPlainText()];

    return Semantics(
      label: '$label: ${spoken.join(', ').replaceAll('\n', ' ')}',
      excludeSemantics: true,
      child: StatusInset(
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (_showsNumbers)
              Row(
                children: [
                  for (final (index, number) in numbers.indexed)
                    Expanded(
                      // The first plate is twice as wide.
                      flex: index == 0 ? 2 : 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text.rich(
                            number,
                            textAlign: TextAlign.center,
                            style: _numbers,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String key, String label, int value) {
    return Expanded(
      child: StatusInset(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.frameGroove, AppColors.frameIron],
            ),
          ),
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$value',
                  key: ValueKey(key),
                  style: const TextStyle(
                    color: AppColors.frameBronzeLight,
                    fontSize: 19,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    shadows: _engraved,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
