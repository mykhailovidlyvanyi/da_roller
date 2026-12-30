//lib/widgets/dm/npc_hero_sheet.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/data/l10n/stunt/stunt_translations.dart';
import 'package:da_roller/data/stunts/combat_stunts.dart';
import 'package:da_roller/data/stunts/spell_stunts.dart';
import 'package:da_roller/controllers/spell_casts_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/turn_runner.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/turn_rolls.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/shared_turn.dart';
import 'package:da_roller/models/battle_map/token_effect.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/spell_cast.dart';
import 'package:da_roller/widgets/battle_map/spell_turn_panel.dart';
import 'package:da_roller/widgets/character/character_controller.dart';

// A saved NPC on the hero sheet: the attributes column on the left in its
// two states, combat, melee and ranged weapons, spells, talents, equipment
// and notes, as a hero of a player has them. The NPC's own header and
// powers take the place of the hero block, languages and money.
class NpcHeroSheet extends StatelessWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;
  final RollDice onRoll;
  final bool attributesFolded;
  final ValueChanged<bool> onAttributesFoldedChanged;

  // The tokens of the NPC on the battle map and the one [npc] is now, null for
  // the NPC itself, see NpcCopy.
  final List<BattleMapToken> copies;
  final String? openCopyId;
  final ValueChanged<String?>? onCopyOpened;

  // What the attacks and spells of [npc] do to their targets on the battle
  // map. Without [resolvesAttacks] it only asks for the tests, see
  // BattleRules.
  final TargetActionResolver? targets;
  final bool resolvesAttacks;

  // See CharacterController.
  final TurnRolls? turnRolls;
  final SharedTurn? sharedTurn;
  final Widget Function(Widget sheet, HeroTurn turn)? layoutBuilder;
  final ValueChanged<bool>? onMapGrimoireChanged;
  final OnRollDropped? onRollDropped;
  final ValueChanged<SpellCast>? onSpellCast;
  final SpellCaster? caster;
  final VoidCallback? Function(TokenEffect effect)? endSpell;

  // The tries to break free of a spell, see spellEscapeButtons.
  final List<SpellEscapeButton> Function(TokenEffect effect)? escapesOf;

  // Goes back to the form.
  final VoidCallback onEdit;

  const NpcHeroSheet({
    super.key,
    required this.npc,
    required this.onChanged,
    required this.onRoll,
    required this.attributesFolded,
    required this.onAttributesFoldedChanged,
    required this.onEdit,
    this.copies = const [],
    this.openCopyId,
    this.onCopyOpened,
    this.targets,
    this.resolvesAttacks = true,
    this.turnRolls,
    this.sharedTurn,
    this.layoutBuilder,
    this.onMapGrimoireChanged,
    this.onRollDropped,
    this.onSpellCast,
    this.caster,
    this.endSpell,
    this.escapesOf,
  });

  @override
  Widget build(BuildContext context) {
    final hits = resolvesAttacks ? targets : null;
    final tests = targets?.tests == null ? null : targets;

    return CharacterController(
      key: ValueKey('npc-hero-sheet-${npc.id}-$openCopyId'),
      character: npc.character,
      onCharacterChanged: (character) =>
          onChanged(npc.copyWith(character: character)),
      onRoll: onRoll,
      attributesFolded: attributesFolded,
      onAttributesFoldedChanged: onAttributesFoldedChanged,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _NpcHeader(npc: npc, onChanged: onChanged, onEdit: onEdit),
          if (copies.isNotEmpty)
            _CopyPicker(
              copies: copies,
              openId: openCopyId,
              onOpened: onCopyOpened,
            ),
        ],
      ),
      abilitiesExtra: _NpcPowers(npc: npc),
      extraSpells: npc.customSpells,
      defenceOverride: npc.defenseOverride,
      speedOverride: npc.speedOverride,
      armorRatingOverride: npc.armorRatingOverride,
      statsOf: hits?.statsOf,
      effectsOnTarget: targets?.effectsOn,
      isTargetHere: targets?.isTargetHere,
      asksForHit: hits?.asksForHit,
      onAskForHit: hits?.askForHit,
      answerTo: hits?.answerTo,
      onTargetHit: hits?.hitTarget,
      onTargetsHit: hits?.hitTargets,
      onTargetHealed: hits?.healTarget,
      onTargetsHealed: hits?.healTargets,
      onTargetRevived: hits?.reviveTarget,
      // The NPC itself has no token, see TargetActionResolver.takeHealth.
      selfTarget: hits == null
          ? null
          : openCopyId == null
          ? RollTarget(name: npc.name, tokenId: npc.id)
          : hits.selfTarget,
      targetsInReach: hits?.targetsInReach,
      onRequestTest: tests?.requestSpellTest,
      castTestOf: tests?.castTestOf,
      castSecondaryTestsOf: tests?.castSecondaryTestsOf,
      onSpellTestsClosed: tests?.closeSpellTests,
      onTurnReset: tests?.startTurn,
      onEncounterEnd: tests?.cancelTests,
      isCastOpen: tests?.isCastOpen,
      awaitedTargetsOf: tests?.awaitedTargetsOf,
      onRollDropped: onRollDropped,
      onSpellCast: onSpellCast,
      caster: caster,
      endSpell: endSpell,
      escapesOf: escapesOf,
      turnRolls: turnRolls,
      sharedTurn: sharedTurn,
      layoutBuilder: layoutBuilder,
      onMapGrimoireChanged: onMapGrimoireChanged,
    );
  }
}

// The name and description of the NPC, whether players see its rolls, and
// the way back to the form.
class _NpcHeader extends StatelessWidget {
  final Npc npc;
  final ValueChanged<Npc> onChanged;
  final VoidCallback onEdit;

  const _NpcHeader({
    required this.npc,
    required this.onChanged,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = npc.name.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.npcSheet.toUpperCase(),
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
            letterSpacing: 3,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? l10n.npcUnnamed : name,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (npc.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      npc.description.trim(),
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              key: const ValueKey('npc-edit'),
              onPressed: onEdit,
              icon: const Icon(Icons.edit, size: 18),
              label: Text(l10n.npcEdit),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          key: const ValueKey('npc-hides-roll-details'),
          contentPadding: EdgeInsets.zero,
          dense: true,
          activeThumbColor: AppColors.action,
          secondary: Icon(
            npc.hidesRollDetails ? Icons.visibility_off : Icons.visibility,
            color: npc.hidesRollDetails ? AppColors.action : AppColors.muted,
          ),
          title: Text(l10n.npcHidesRollDetails),
          subtitle: Text(
            npc.hidesRollDetails
                ? l10n.npcHidesRollDetailsOn
                : l10n.npcHidesRollDetailsOff,
            style: const TextStyle(color: AppColors.muted),
          ),
          value: npc.hidesRollDetails,
          onChanged: (v) => onChanged(npc.copyWith(hidesRollDetails: v)),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// Whose Health, Mana, ammunition, effects and turn the sheet shows: those of a
// copy on the battle map, or of the NPC new copies start from.
class _CopyPicker extends StatelessWidget {
  final List<BattleMapToken> copies;
  final String? openId;
  final ValueChanged<String?>? onOpened;

  const _CopyPicker({
    required this.copies,
    required this.openId,
    required this.onOpened,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    Widget chip(String? id, String label) => ChoiceChip(
      key: ValueKey('npc-copy-${id ?? 'template'}'),
      label: Text(label),
      selected: id == openId,
      showCheckmark: false,
      selectedColor: AppColors.surfaceRaised,
      backgroundColor: AppColors.background,
      side: BorderSide(
        color: id == openId ? AppColors.selected : AppColors.border,
      ),
      onSelected: (_) => onOpened?.call(id),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip(null, l10n.npcTemplate),
            for (final copy in copies) chip(copy.id, copy.label),
          ],
        ),
        Text(
          l10n.npcCopiesHint,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

// Favoured stunts, custom stunts and the powers of the stat block, each name in bold
// before what it does.
class _NpcPowers extends StatelessWidget {
  final Npc npc;

  const _NpcPowers({required this.npc});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final powers = npc.powers
        .where((p) => p.name.trim().isNotEmpty || p.description.isNotEmpty)
        .toList();
    final languageCode = Localizations.localeOf(context).languageCode;
    final customStunts = [
      for (final stunt in npc.customStunts)
        if (stunt.name.trim().isNotEmpty) stunt.toStunt(),
    ];
    final note = npc.favoredStunts.trim();
    final favored = [
      for (final stunt in [...customStunts, ...combatStunts, ...spellStunts])
        if (npc.favoriteStuntIds.contains(stunt.id))
          getStuntName(stunt, languageCode),
      if (note.isNotEmpty) note,
    ].join(', ');

    if (powers.isEmpty && customStunts.isEmpty && favored.isEmpty) {
      return const SizedBox.shrink();
    }

    const nameStyle = TextStyle(
      color: AppColors.foreground,
      fontWeight: FontWeight.bold,
      fontStyle: FontStyle.italic,
    );

    Widget line(String name, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(color: AppColors.secondary, height: 1.35),
          children: [
            TextSpan(text: '$name: ', style: nameStyle),
            TextSpan(text: text),
          ],
        ),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (favored.isNotEmpty) line(l10n.npcFavoredStunts, favored),
          for (final stunt in customStunts)
            line(
              '${stunt.customName} (${l10n.npcStuntPoints(stunt.costLabel)})',
              stunt.customDescription ?? '',
            ),
          for (final power in powers)
            line(power.name.trim(), power.description.trim()),
        ],
      ),
    );
  }
}
