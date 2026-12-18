//lib/widgets/character/spells/spell_numbers.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/active_spell_service.dart';
import 'package:da_roller/services/own_bonus_service.dart';
import 'package:da_roller/services/spell_roll_service.dart';
import 'package:da_roller/widgets/character/common/roll_numbers.dart';
import 'package:da_roller/widgets/character/spells/spell_cast_buttons.dart';
import 'package:da_roller/widgets/character/spells/spell_casting.dart';

// The numbers of a spell with the effects in them, colored as in
// roll_numbers.dart. The actions block and the grimoire share them.

// "5 Mana". A dearer spell is red.
TextSpan spellCostSpan(
  AppLocalizations l10n,
  SpellCasting casting,
  Spell spell,
) {
  final cost = casting.costOf(spell);

  return numberSpan(l10n.actionManaCost(cost), cost, -casting.spellsCost);
}

// "+3": what the casting roll adds to its dice.
TextSpan spellCastingSpan(SpellCasting casting, Spell spell) {
  final roll = casting.castingRoll(spell);

  return modifierSpan(roll, casting.effectsOn(roll));
}

// "2d6 + 3 pen.", or null for a spell without damage or healing.
TextSpan? spellEffectSpan(
  AppLocalizations l10n,
  SpellCasting casting,
  Spell spell,
) {
  final roll = casting.effectRoll(spell);
  if (roll == null) return null;

  return TextSpan(
    children: [
      damageSpan(roll, casting.effectsOn(roll)),
      if (casting.effectOf(spell)!.isPenetrating)
        TextSpan(text: ' ${l10n.spellPenetratingShort}'),
    ],
  );
}

// The test of the targets against the spellpower, or [noTest] with the
// spellpower alone.
TextSpan spellResistSpan(
  AppLocalizations l10n,
  String languageCode,
  SpellCasting casting,
  Spell spell, {
  required String Function(int power) noTest,
}) {
  final power = casting.spellpower(spell);

  return numberSpan(
    spellResistText(l10n, languageCode, casting, spell) ?? noTest(power),
    power,
    casting.spellpowerBonus,
  );
}

// A line for each number of the spell with what it is made of. The spellpower
// is there only while spells in effect change it, the Mana also when a talent
// makes the spell cheaper.
class SpellNumberDetails extends StatelessWidget {
  final Spell spell;
  final SpellCasting casting;
  final TextStyle? style;

  const SpellNumberDetails({
    super.key,
    required this.spell,
    required this.casting,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final castingRoll = casting.castingRoll(
      spell,
      attributeLabel: l10n.attribute,
      focusLabel: l10n.focus,
    );
    final effectRoll = casting.effectRoll(
      spell,
      attributeLabel: l10n.attribute,
      bonusLabel: l10n.spellBonus,
    );
    final isHealing = casting.effectOf(spell)?.kind == SpellRollKind.healing;

    NumberSource part(int value, String label, {int change = 0}) =>
        (value: value > 0 ? '+$value' : '$value', label: label, change: change);

    List<NumberSource> fromSpells(
      int Function(SpellModifiers modifiers) value, {
      bool isPenalty = false,
    }) => [
      for (final inEffect in casting.spellsInEffect)
        if (value(inEffect.modifiers) case final bonus when bonus != 0)
          part(
            bonus,
            getSpellName(inEffect.spell, languageCode),
            change: isPenalty ? -bonus : bonus,
          ),
    ];

    final lines = <(String, TextSpan, List<NumberSource>)>[
      (
        l10n.spellCasting,
        spellCastingSpan(casting, spell),
        rollSources(
          castingRoll,
          casting.effectsOn(castingRoll),
          attributeName: SpellRollService.magicAttribute,
          languageCode: languageCode,
        ),
      ),
      if (effectRoll != null)
        (
          isHealing ? l10n.healingShort : l10n.damage,
          spellEffectSpan(l10n, casting, spell)!,
          rollSources(
            effectRoll,
            casting.effectsOn(effectRoll),
            attributeName: casting.effectOf(spell)!.attribute,
            languageCode: languageCode,
          ),
        ),
      if (casting.spellsCost != 0 || casting.discountOf(spell) != 0)
        (
          l10n.mana,
          numberSpan(
            '${casting.costOf(spell)}',
            casting.costOf(spell),
            -casting.spellsCost,
          ),
          [
            part(
              spell.manaCostAt(casting.stepOf(spell)),
              l10n.combatSourceBase,
            ),
            if (casting.discountOf(spell) != 0)
              part(
                -casting.discountOf(spell),
                getTalentName(
                  'talent.${OwnBonusService.talentOf(spell.school)}.name',
                  languageCode,
                ),
              ),
            if (casting.armorStrain != 0)
              part(casting.armorStrain, l10n.armorStrain),
            ...fromSpells((m) => m.castingCost, isPenalty: true),
          ],
        ),
      if (casting.spellpowerBonus != 0)
        (
          l10n.spellpower,
          numberSpan(
            '${casting.spellpower(spell)}',
            casting.spellpower(spell),
            casting.spellpowerBonus,
          ),
          [
            part(10, l10n.combatSourceBase),
            ...rollSources(
              castingRoll,
              const [],
              attributeName: SpellRollService.magicAttribute,
              languageCode: languageCode,
            ),
            ...fromSpells((m) => m.spellpower),
          ],
        ),
    ];

    return Text.rich(
      TextSpan(
        children: [
          for (final (index, (label, number, sources)) in lines.indexed) ...[
            TextSpan(text: '${index == 0 ? '' : '\n'}$label: '),
            number,
            ...sourceSpans(sources),
          ],
        ],
      ),
      style: style,
    );
  }
}
