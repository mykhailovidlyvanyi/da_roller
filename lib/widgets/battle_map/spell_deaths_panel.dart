//lib/widgets/battle_map/spell_deaths_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/spell_deaths_controller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/spell_death.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/dm/spared_hit.dart';
import 'package:da_roller/services/spell_turn_service.dart';
import 'package:da_roller/theme/app_colors.dart';

// A death some spells answer to, for the game master to confirm: what will happen and to
// whom. Several of them come one after another. The hits that did nothing to a spirit are
// here too, as the game master may count them.
class SpellDeathsPanel extends StatelessWidget {
  static const double width = 300;

  final SpellDeathsController deaths;

  const SpellDeathsPanel({super.key, required this.deaths});

  // Null while there is nothing to tell of.
  static SpellDeathsPanel? of(SpellDeathsController deaths) =>
      deaths.awaited == null && deaths.sparedHits.isEmpty
      ? null
      : SpellDeathsPanel(deaths: deaths);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      key: const ValueKey('spell-deaths-panel'),
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.testRequest),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            // TODO: Think how to show the requests as a stack, so that the game master
            // sees there are several. Now the next one takes the place of the last at
            // once, and a double tap answers it too.
            if (deaths.awaited case final death?) _buildDeath(death, l10n),
            for (final hit in deaths.sparedHits) _buildHit(hit, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildDeath(SpellDeath death, AppLocalizations l10n) {
    final map = deaths.battleMap.map;
    final dead = map.tokenById(death.tokenId);
    if (dead == null) return const SizedBox.shrink();

    return Column(
      key: ValueKey('spell-death-${death.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        _title(
          death.isDying
              ? l10n.spellDyingTitle(dead.label)
              : l10n.spellDeathTitle(dead.label),
        ),
        for (final DeathReaction(:effect) in death.reactions) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _nameOf(effect, l10n),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _note(_whatHappens(map, dead, effect, l10n)),
            ],
          ),
        ],
        // They may be brought back before anything of this happens.
        for (final step in SpellTurnService.stepsOf(
          map,
        ).whereType<SpellWardStep>())
          if (step.target.id == dead.id)
            _note(l10n.spellDeathWard(_nameOf(step.effect, l10n))),
        _buttons(
          yes: (
            key: 'confirm-death',
            label: l10n.spellDeathConfirm,
            onPressed: () => deaths.confirm(
              death,
              spiritNameOf: (name) => l10n.spellSpiritName(name),
            ),
          ),
          no: (
            key: 'decline-death',
            label: l10n.spellDeathDecline,
            onPressed: () => deaths.decline(death),
          ),
        ),
      ],
    );
  }

  static String _nameOf(SpellEffect effect, AppLocalizations l10n) =>
      switch (findSpellById(effect.spellId)) {
        final spell? => getSpellName(spell, l10n.localeName),
        null => effect.spellId,
      };

  static String _whatHappens(
    BattleMap map,
    BattleMapToken dead,
    SpellEffect effect,
    AppLocalizations l10n,
  ) {
    final rule = spellEffectRules[effect.ruleId]!.death!;
    String nameOf(String id) => map.tokenById(id)?.label ?? '';

    switch (rule.result) {
      case SpellDeathResult.blast:
        final names = [
          for (final target in map.blastTargetsOf(dead.id, effect))
            target.label,
        ].join(', ');
        return names.isEmpty
            ? l10n.spellDeathBlastNobody(rule.meters)
            : l10n.spellDeathBlast('${rule.roll!.diceCount}d6', names);
      case SpellDeathResult.move:
        return l10n.spellDeathMove(rule.meters, nameOf(effect.casterId));
      case SpellDeathResult.spirit:
        // TODO: Rethink this text. In Ukrainian it reads like a form, and it tells of
        // rounds, while a spirit has so many turns of its own.
        return l10n.spellDeathSpirit(
          nameOf(effect.casterId),
          BattleMap.spiritRounds(effect),
        );
      case SpellDeathResult.health:
        return l10n.spellDeathHealth(nameOf(effect.targetId));
      case SpellDeathResult.mana:
        return l10n.spellDeathMana(nameOf(effect.targetId));
    }
  }

  Widget _buildHit(SparedHit hit, AppLocalizations l10n) => Column(
    key: ValueKey('spared-hit-${hit.key}'),
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      _title(hit.target.name),
      _note(l10n.spellSparedHit(hit.damage)),
      _buttons(
        yes: (
          key: 'count-hit',
          label: l10n.spellSparedHitCount,
          onPressed: () => deaths.countHit(hit),
        ),
        no: (
          key: 'dismiss-hit',
          label: l10n.zoneEventDismiss,
          onPressed: () => deaths.dismissHit(hit),
        ),
      ),
    ],
  );

  static Widget _buttons({
    required ({String key, String label, VoidCallback onPressed}) yes,
    required ({String key, String label, VoidCallback onPressed}) no,
  }) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      OutlinedButton(
        key: ValueKey(yes.key),
        onPressed: yes.onPressed,
        child: Text(yes.label),
      ),
      TextButton(
        key: ValueKey(no.key),
        onPressed: no.onPressed,
        child: Text(no.label),
      ),
    ],
  );

  static Widget _title(String text) => Text(
    text,
    style: const TextStyle(
      color: AppColors.secondary,
      fontWeight: FontWeight.bold,
    ),
  );

  static Widget _note(String text) => Text(
    text,
    style: const TextStyle(color: AppColors.secondary, fontSize: 12),
  );
}
