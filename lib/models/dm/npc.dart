//lib/models/dm/npc.dart

import 'dart:math';

import 'package:uuid/uuid.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/stunts/stunt.dart';
import 'package:da_roller/models/talents/talent_level.dart';

// A character of the game master. Its sheet is a hero's: attributes with
// focuses, Health and Mana, weapons, armour and items from the catalog or
// made for it alone, talents and spells. On top of that it has what a stat
// block of the rule books gives and a hero does not: a short description,
// powers, custom stunts and spells and combat ratings set by hand.
class Npc {
  // Lowercase ids of the attributes, in the order of a stat block.
  static const List<String> attributeIds = [
    'communication',
    'constitution',
    'cunning',
    'dexterity',
    'magic',
    'perception',
    'strength',
    'willpower',
  ];

  // Where the focuses, talents and weapon groups typed into an NPC come
  // from.
  static const talentSource = CharacterTalentSource(
    type: CharacterTalentSourceType.other,
    id: 'npc',
  );
  static const weaponGroupSource = CharacterWeaponProficiencySource(
    type: CharacterWeaponProficiencySourceType.other,
    id: 'npc',
  );

  final String id;

  // The hero sheet of the NPC: name, attributes, combat, inventory,
  // equipment, talents, weapon groups, catalog spells and notes.
  final Character character;

  // A short line under the name, like what the NPC is.
  final String description;

  // What an older file says about favoured stunts beyond the stunts the app
  // knows. The favourite stunts themselves are on the hero sheet, as those
  // of a hero are.
  final String favoredStunts;

  final List<NpcPower> powers;

  // Stunts only this NPC has.
  final List<NpcStunt> customStunts;

  // Spells only this NPC knows, with their own texts.
  final List<Spell> customSpells;

  // Combat ratings of the stat block set by hand. Null works them out from
  // the attributes and the equipment, as for a hero.
  final int? defenseOverride;
  final int? speedOverride;
  final int? armorRatingOverride;

  // Whether the rolls of this NPC go to the players at the table. Off keeps
  // them on the game master's screen only.
  final bool sharesRolls;

  // True once the game master saved the NPC: it shows as a hero sheet.
  // False while it is being created or edited in the form.
  final bool isSaved;

  Npc({
    String? id,
    Character? character,
    this.description = '',
    this.favoredStunts = '',
    this.powers = const [],
    this.customStunts = const [],
    this.customSpells = const [],
    this.defenseOverride,
    this.speedOverride,
    this.armorRatingOverride,
    this.sharesRolls = true,
    this.isSaved = false,
  }) : id = id ?? const Uuid().v4(),
       character = character ?? Character();

  String get name => character.info.name;

  CharacterAttribute _attributeOf(String attributeId) => character.attributes
      .firstWhere((attribute) => attribute.name.toLowerCase() == attributeId);

  int attribute(String attributeId) => _attributeOf(attributeId).value;

  // Focus ids of one attribute, in the order they were added.
  List<String> focusesOf(String attributeId) => [
    for (final focus in _attributeOf(attributeId).focuses) focus.focusId,
  ];

  List<String> get focuses => [
    for (final attribute in character.attributes)
      for (final focus in attribute.focuses) focus.focusId,
  ];

  List<WeaponGroup> get weaponGroups => character.weaponGroups;

  Npc withName(String name) => copyWith(
    character: character.copyWith(info: character.info.copyWith(name: name)),
  );

  // The class decides what a mage has: a mage weapon, the Arcane Lance and
  // armour strain. Empty for none.
  Npc withClass(String classId) => copyWith(
    character: character.copyWith(
      info: character.info.copyWith(characterClassId: classId),
    ),
  );

  Npc withNotes(String notes) => copyWith(
    character: character.copyWith(info: character.info.copyWith(notes: notes)),
  );

  Npc _withAttribute(
    String attributeId,
    CharacterAttribute Function(CharacterAttribute) change,
  ) => copyWith(
    character: character.copyWith(
      attributes: [
        for (final attribute in character.attributes)
          attribute.name.toLowerCase() == attributeId
              ? change(attribute)
              : attribute,
      ],
    ),
  );

  // The value of a stat block is typed as it is: it replaces whatever the
  // attribute had.
  Npc withAttribute(String attributeId, int value) => _withAttribute(
    attributeId,
    (attribute) => CharacterAttribute(
      name: attribute.name,
      baseValue: value,
      focuses: attribute.focuses,
    ),
  );

  // Adds a focus to the attribute its id starts with.
  Npc withFocus(String focusId) {
    if (focuses.contains(focusId)) return this;

    final attributeId = focusId.split('_').first;

    return _withAttribute(
      attributeId,
      (attribute) => attribute.copyWith(
        focuses: [
          ...attribute.focuses,
          CharacterFocusAssignment.manual(focusId),
        ],
      ),
    );
  }

  Npc withoutFocus(String focusId) => copyWith(
    character: character.copyWith(
      attributes: [
        for (final attribute in character.attributes)
          attribute.copyWith(
            focuses: attribute.focuses
                .where((focus) => focus.focusId != focusId)
                .toList(),
          ),
      ],
    ),
  );

  Npc withWeaponGroup(WeaponGroup group, {required bool selected}) {
    final groups = weaponGroups.where((g) => g != group).toList();
    if (selected) groups.add(group);

    // Kept in the order of the catalog, whatever order they were picked in.
    groups.sort((a, b) => a.index.compareTo(b.index));

    return copyWith(
      character: character.copyWith(
        weaponProficiencies: [
          for (final g in groups)
            CharacterWeaponProficiency(group: g, source: weaponGroupSource),
        ],
      ),
    );
  }

  // Adds the talent at [level], or moves it to [level] when the NPC has it.
  Npc withTalent(String talentId, TalentLevel level) => copyWith(
    character: character.copyWith(
      talents: [
        for (final talent in character.talents)
          if (talent.talentId != talentId) talent,
        CharacterTalent(talentId: talentId, level: level, source: talentSource),
      ],
    ),
  );

  Npc withoutTalent(String talentId) => copyWith(
    character: character.copyWith(
      talents: character.talents
          .where((talent) => talent.talentId != talentId)
          .toList(),
      talentFocusIds: {...character.talentFocusIds}..remove(talentId),
    ),
  );

  Npc withCatalogSpell(String spellId, {required bool known}) {
    final ids = character.spellIds.where((id) => id != spellId).toList();
    if (known) ids.add(spellId);

    return copyWith(character: character.copyWith(spellIds: ids));
  }

  List<String> get favoriteStuntIds => character.favoriteStuntIds;

  Npc withFavoriteStunt(String stuntId, {required bool isFavorite}) => copyWith(
    character: character.withFavoriteStunt(stuntId, isFavorite: isFavorite),
  );

  // Custom stunts the stunt points of a roll can buy. One without a name
  // yet is left out.
  List<Stunt> customStuntsFor(DiceRollType rollType) => [
    for (final stunt in customStunts)
      if (stunt.kind.rollType == rollType && stunt.name.trim().isNotEmpty)
        stunt.toStunt(),
  ];

  // Removes the stunt with its star.
  Npc withoutCustomStunt(String stuntId) => copyWith(
    customStunts: customStunts.where((s) => s.id != stuntId).toList(),
  ).withFavoriteStunt(stuntId, isFavorite: false);

  // Sets the most Health, and Mana with null for an NPC without it. An NPC
  // that was unhurt stays unhurt; a hurt one keeps its wounds. The turn and
  // the effects of an encounter go on.
  Npc withHealthAndMana({required int maxHealth, required int? maxMana}) {
    final combat = character.combat;

    int current(int? now, int? oldMax, int newMax) =>
        now == null || now == oldMax ? newMax : min(now, newMax);

    return copyWith(
      character: character.copyWith(
        combat: CharacterCombat(
          shieldActive: combat.shieldActive,
          maxHealth: maxHealth,
          currentHealth: current(
            combat.currentHealth,
            combat.maxHealth,
            maxHealth,
          ),
          maxMana: maxMana,
          currentMana: maxMana == null
              ? null
              : current(combat.currentMana, combat.maxMana, maxMana),
          includeArmor: combat.includeArmor,
          penetratingDamage: combat.penetratingDamage,
          isMounted: combat.isMounted,
          isProne: combat.isProne,
          customValues: combat.customValues,
          bonusHealth: combat.bonusHealth,
          bonusMana: combat.bonusMana,
          dyingRoundsPassed: combat.dyingRoundsPassed,
          effects: combat.effects,
          spells: combat.spells,
          unloadedWeaponIds: combat.unloadedWeaponIds,
          isInEncounter: combat.isInEncounter,
          majorActionsUsed: combat.majorActionsUsed,
          minorActionsUsed: combat.minorActionsUsed,
          hasHalfMoveLeft: combat.hasHalfMoveLeft,
          metersLeft: combat.metersLeft,
          runMetersLeft: combat.runMetersLeft,
          metersPaid: combat.metersPaid,
          runMetersPaid: combat.runMetersPaid,
          canMoveBecomeRun: combat.canMoveBecomeRun,
        ),
      ),
    );
  }

  Npc copyWith({
    Character? character,
    String? description,
    String? favoredStunts,
    List<NpcPower>? powers,
    List<NpcStunt>? customStunts,
    List<Spell>? customSpells,
    int? Function()? defenseOverride,
    int? Function()? speedOverride,
    int? Function()? armorRatingOverride,
    bool? sharesRolls,
    bool? isSaved,
  }) {
    return Npc(
      id: id,
      character: character ?? this.character,
      description: description ?? this.description,
      favoredStunts: favoredStunts ?? this.favoredStunts,
      powers: powers ?? this.powers,
      customStunts: customStunts ?? this.customStunts,
      customSpells: customSpells ?? this.customSpells,
      defenseOverride: defenseOverride == null
          ? this.defenseOverride
          : defenseOverride(),
      speedOverride: speedOverride == null
          ? this.speedOverride
          : speedOverride(),
      armorRatingOverride: armorRatingOverride == null
          ? this.armorRatingOverride
          : armorRatingOverride(),
      sharesRolls: sharesRolls ?? this.sharesRolls,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}

// A named power and what it does, like "Dissipate: once per encounter...".
class NpcPower {
  // Keeps the row's fields in place when a row above it is removed.
  final String id;
  final String name;
  final String description;

  NpcPower({String? id, this.name = '', this.description = ''})
    : id = id ?? const Uuid().v4();

  NpcPower copyWith({String? name, String? description}) {
    return NpcPower(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }
}

// The table a custom stunt is in: bought after an attack or after casting a
// spell.
enum NpcStuntKind {
  combat(DiceRollType.attack),
  spell(DiceRollType.spellcasting);

  final DiceRollType rollType;

  const NpcStuntKind(this.rollType);
}

// A stunt only one NPC has, like "Fade Burst (3 SP): ...".
class NpcStunt {
  // Starts with "custom_", so it never meets the id of a rulebook stunt.
  final String id;
  final String name;
  final String description;

  // The lowest number of stunt points the stunt costs, at least 1.
  final int cost;

  // True when more points can be spent on it for a bigger effect.
  final bool isScalable;

  final NpcStuntKind kind;

  NpcStunt({
    String? id,
    this.name = '',
    this.description = '',
    this.cost = 1,
    this.isScalable = false,
    this.kind = NpcStuntKind.combat,
  }) : assert(cost > 0),
       id = id ?? 'custom_${const Uuid().v4()}';

  Stunt toStunt() => Stunt(
    id: id,
    cost: cost,
    isScalable: isScalable,
    customName: name.trim(),
    customDescription: description.trim(),
  );

  NpcStunt copyWith({
    String? name,
    String? description,
    int? cost,
    bool? isScalable,
    NpcStuntKind? kind,
  }) {
    return NpcStunt(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      isScalable: isScalable ?? this.isScalable,
      kind: kind ?? this.kind,
    );
  }
}
