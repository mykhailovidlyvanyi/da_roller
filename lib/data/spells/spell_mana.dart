//lib/data/spells/spell_mana.dart

// The rules of the spells that change the Mana of others, stop their spells or take
// them off. Those that work through a zone are in spellZoneRules.

const String manaCleanseId = 'mana_cleanse';
const String spellShieldId = 'spell_shield';

// How near to the one with Mana Cleanse a spell has to be cast for them to stop it,
// in metres.
const int manaCleanseMeters = 16;

class SpellManaRule {
  // The Mana the target loses for each power step, whatever comes of their test.
  final int lostPerStep;

  // Whether the spell does nothing to those without Mana.
  final bool needsMana;

  const SpellManaRule({this.lostPerStep = 0, this.needsMana = false});
}

const Map<String, SpellManaRule> spellManaRules = {
  'mana_clash': SpellManaRule(lostPerStep: 2, needsMana: true),
};

// What a spell takes off, with a test of the caster against the spellpower.
enum SpellDispelRule {
  // The spells on the target, each with a test of its own.
  onTarget,

  // Those on all in its area, and the zones with their middle there, with one test.
  inArea,
}

const Map<String, SpellDispelRule> spellDispelRules = {
  'dispel_magic': SpellDispelRule.onTarget,
  'anti_magic_burst': SpellDispelRule.inArea,
};

// The test of the caster of such a spell.
const String dispelFocusId = 'magic_spirit';
