//lib/services/character_json_codec.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/actions/combat_effect.dart';
import 'package:da_roller/models/ammunition/ammunition.dart';
import 'package:da_roller/models/ammunition/ammunition_stack.dart';
import 'package:da_roller/models/ammunition/ammunition_storage.dart';
import 'package:da_roller/models/ammunition/ammunition_type.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_combat.dart';
import 'package:da_roller/models/character/character_creation_steps.dart';
import 'package:da_roller/models/character/character_equipment.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_health.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/models/character/character_inventory.dart';
import 'package:da_roller/models/character/character_language.dart';
import 'package:da_roller/models/character/character_language_source.dart';
import 'package:da_roller/models/character/character_mana.dart';
import 'package:da_roller/models/character/character_money.dart';
import 'package:da_roller/models/character/character_roll_background_bonus.dart';
import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/character/character_talent_source.dart';
import 'package:da_roller/models/character/character_weapon_proficiency.dart';
import 'package:da_roller/models/character/home_county.dart';
import 'package:da_roller/models/character/miscellaneous_item.dart';
import 'package:da_roller/models/character/combat_stat.dart';
import 'package:da_roller/models/equipment/armor.dart';
import 'package:da_roller/models/equipment/armor_type.dart';
import 'package:da_roller/models/equipment/shield.dart';
import 'package:da_roller/models/spells/active_spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/models/weapons/melee_weapon.dart';
import 'package:da_roller/models/weapons/ranged_weapon.dart';
import 'package:da_roller/models/weapons/reload_action.dart';
import 'package:da_roller/models/weapons/strike_type.dart';
import 'package:da_roller/models/weapons/weapon.dart';
import 'package:da_roller/models/weapons/weapon_attribute.dart';
import 'package:da_roller/services/character_class_service.dart';

typedef _Json = Map<String, dynamic>;

/// Turns a character into the text of an export file and back.
///
/// The file is JSON: a format marker, the format version and the
/// character. Enums are stored by name (stable ids where they have one),
/// the avatar as base64.
class CharacterJsonCodec {
  // Marks a file as a character exported from this app.
  static const String format = 'da_roller.character';

  // Raise it when the file layout changes in a way older versions of the
  // app cannot read, and teach decode to read the older versions.
  //
  // Version 2 keeps the source of every weapon proficiency. Version 1 kept
  // only the groups: their sources are worked out when it is read.
  static const int version = 2;

  // Extension of export files, without the leading dot.
  static const String fileExtension = 'json';

  const CharacterJsonCodec();

  String encode(Character character) {
    return const JsonEncoder.withIndent('  ').convert({
      'format': format,
      'version': version,
      'character': _character(character),
    });
  }

  Uint8List encodeBytes(Character character) {
    return Uint8List.fromList(utf8.encode(encode(character)));
  }

  /// Reads a character from the text of an export file. Throws a
  /// [FormatException] when the text is not a character file of a version
  /// this app can read.
  ///
  /// The character keeps the id from the file, see [Character.copyWith] to
  /// give it a new one.
  Character decode(String source) {
    final Object? json;

    try {
      json = jsonDecode(source);
    } on FormatException {
      throw const FormatException('The file is not JSON.');
    }

    if (json is! Map<String, dynamic> || json['format'] != format) {
      throw const FormatException('The file is not a character file.');
    }

    final fileVersion = json['version'];

    if (fileVersion is! int || fileVersion < 1 || fileVersion > version) {
      throw FormatException(
        'Unsupported character file version: $fileVersion.',
      );
    }

    try {
      return _readCharacter(_map(json['character']), fileVersion);
    } on FormatException {
      rethrow;
    } catch (error) {
      // Wrong types and values the models reject.
      throw FormatException('The character file is damaged: $error');
    }
  }

  Character decodeBytes(Uint8List bytes) {
    final String source;

    try {
      source = utf8.decode(bytes);
    } on FormatException {
      throw const FormatException('The file is not text.');
    }

    return decode(source);
  }

  // -- Writing --------------------------------------------------------------

  _Json _character(Character character) => {
    'id': character.id,
    'status': character.status.name,
    'creationStep': character.creationStep?.id,
    'info': _info(character.info),
    'level': character.level,
    'unspentAdvances': character.unspentAdvances,
    'attributes': character.attributes.map(_attribute).toList(),
    'combat': _combat(character.combat),
    'inventory': _inventory(character.inventory),
    'equipment': _equipment(character.equipment),
    'money': character.money.totalCopperCoins,
    'classSelection': _classSelection(character.classSelection),
    'weaponProficiencies': [
      for (final proficiency in character.weaponProficiencies)
        {
          'group': proficiency.group.name,
          'source': {
            'type': proficiency.source.type.name,
            'id': proficiency.source.id,
          },
        },
    ],
    'languages': character.languages.map(_language).toList(),
    'rollBackgroundBonuses': character.rollBackgroundBonuses
        .map(_rollBackgroundBonus)
        .toList(),
    'talents': character.talents.map(_talent).toList(),
    'talentFocusIds': character.talentFocusIds,
    'spellIds': character.spellIds,
    'favoriteStuntIds': character.favoriteStuntIds,
    'startingMoneyRoll': character.startingMoneyRoll,
    'startingWeaponIds': character.startingWeaponIds,
    'health': _health(character.health),
    'mana': _mana(character.mana),
  };

  _Json _info(CharacterInfo info) {
    final avatar = info.avatarBytes;

    return {
      'name': info.name,
      'backgroundId': info.backgroundId,
      'homeCounty': info.homeCounty?.id,
      'additionalBenefit': info.additionalBenefit,
      'characterClassId': info.characterClassId,
      'backgroundBonusAttribute': info.backgroundBonusAttribute,
      'backgroundBonusFocus': info.backgroundBonusFocus,
      'backgroundCaste': info.backgroundCaste,
      'backgroundBonusLanguages': info.backgroundBonusLanguages,
      'age': info.age,
      'gender': info.gender,
      'weight': info.weight,
      'height': info.height,
      'appearance': info.appearance,
      'experience': info.experience,
      'avatar': avatar == null ? null : base64Encode(avatar),
      'race': info.race,
      'goals': info.goals,
      'relationships': info.relationships,
      'notes': info.notes,
      'isGreyWarden': info.isGreyWarden,
      'isTranquil': info.isTranquil,
    };
  }

  _Json _attribute(CharacterAttribute attribute) => {
    'name': attribute.name,
    'baseValue': attribute.baseValue,
    'bonuses': attribute.bonuses,
    'customValue': attribute.customValue,
    'focuses': attribute.focuses.map(_focus).toList(),
    'advanceProgress': attribute.advanceProgress,
  };

  _Json _focus(CharacterFocusAssignment focus) => {
    'focusId': focus.focusId,
    'source': {'type': focus.source.type.name, 'id': focus.source.id},
    'isImproved': focus.isImproved,
  };

  _Json _combat(CharacterCombat combat) => {
    'shieldInUse': combat.shieldActive,
    'maxHealth': combat.maxHealth,
    'currentHealth': combat.currentHealth,
    'maxMana': combat.maxMana,
    'currentMana': combat.currentMana,
    'bonusHealth': combat.bonusHealth,
    'bonusMana': combat.bonusMana,
    'damageTaken': combat.damageTaken,
    'includeArmor': combat.includeArmor,
    'penetratingDamage': combat.penetratingDamage,
    'isMounted': combat.isMounted,
    'isProne': combat.isProne,
    'dyingRoundsPassed': combat.dyingRoundsPassed,
    'effects': [
      for (final effect in combat.effects)
        {
          'kind': effect.kind.name,
          'amount': effect.amount,
          'isFromEarlierTurn': effect.isFromEarlierTurn,
        },
    ],
    'spells': [
      for (final spell in combat.spells)
        {
          'spellId': spell.spellId,
          'step': spell.step,
          'onSelf': spell.onSelf,
          'roundsLeft': spell.roundsLeft,
          'upkeep': spell.upkeep,
          'extensionsLeft': spell.extensionsLeft,
          'endsWithEncounter': spell.endsWithEncounter,
          if (spell.isOfMinutes) 'isOfMinutes': true,
          'castId': ?spell.castId,
          if (spell.isOnMap) 'isOnMap': true,
        },
    ],
    'isInEncounter': combat.isInEncounter,
    'majorActionsUsed': combat.majorActionsUsed,
    'minorActionsUsed': combat.minorActionsUsed,
    'hasHalfMoveLeft': combat.hasHalfMoveLeft,
    'metersLeft': combat.metersLeft,
    'runMetersLeft': combat.runMetersLeft,
    'metersPaid': combat.metersPaid,
    'runMetersPaid': combat.runMetersPaid,
    'canMoveBecomeRun': combat.canMoveBecomeRun,
    'unloadedWeaponIds': combat.unloadedWeaponIds.toList(),
    'customValues': {
      for (final MapEntry(:key, :value) in combat.customValues.entries)
        key.name: value,
    },
  };

  _Json _inventory(CharacterInventory inventory) => {
    'meleeWeapons': inventory.meleeWeapons.map(_meleeWeapon).toList(),
    'rangedWeapons': inventory.rangedWeapons.map(_rangedWeapon).toList(),
    'ammunition': inventory.ammunitionStorage.stacks
        .map(_ammunitionStack)
        .toList(),
    'miscellaneousItems': inventory.miscellaneousItems
        .map(_miscellaneousItem)
        .toList(),
    'armors': inventory.armors.map(_armor).toList(),
    'shields': inventory.shields.map(_shield).toList(),
  };

  _Json _weapon(Weapon weapon) => {
    'id': weapon.id,
    'catalogId': weapon.catalogId,
    'name': weapon.name,
    'attackBonus': weapon.attackBonus,
    'damageDice': weapon.damageDice,
    'damageModifier': weapon.damageModifier,
    'details': weapon.details,
    'isTwoHanded': weapon.isTwoHanded,
    'weaponGroup': weapon.weaponGroup?.name,
    'mainAttribute': weapon.mainAttribute?.name,
    'minStrength': weapon.minStrength,
    'cost': weapon.cost,
  };

  _Json _meleeWeapon(MeleeWeapon weapon) => {
    ..._weapon(weapon),
    'isMageWeapon': weapon.isMageWeapon,
    'strikeType': weapon.strikeType?.name,
  };

  _Json _rangedWeapon(RangedWeapon weapon) => {
    ..._weapon(weapon),
    'shortRange': weapon.shortRange,
    'longRange': weapon.longRange,
    'reload': weapon.reload.name,
    'ammunitionType': weapon.ammunitionType?.name,
  };

  _Json _ammunitionStack(AmmunitionStack stack) => {
    'id': stack.id,
    'catalogId': stack.ammunition.catalogId,
    'name': stack.ammunition.name,
    'details': stack.ammunition.details,
    'type': stack.ammunition.type?.name,
    'quantity': stack.quantity,
    'purchasedQuantity': stack.purchasedQuantity,
  };

  _Json _miscellaneousItem(MiscellaneousItem item) => {
    'id': item.id,
    'catalogId': item.catalogId,
    'name': item.name,
    'quantity': item.quantity,
    'cost': item.cost,
    'details': item.details,
  };

  _Json _armor(Armor armor) => {
    'id': armor.id,
    'catalogId': armor.catalogId,
    'name': armor.name,
    'armorRating': armor.armorRating,
    'armorPenalty': armor.armorPenalty,
    'strain': armor.strain,
    'cost': armor.cost,
    'details': armor.details,
    'type': armor.type.name,
  };

  _Json _shield(Shield shield) => {
    'id': shield.id,
    'catalogId': shield.catalogId,
    'name': shield.name,
    'defenseBonus': shield.defenseBonus,
    'cost': shield.cost,
    'details': shield.details,
  };

  _Json _equipment(CharacterEquipment equipment) => {
    'meleeWeaponId': equipment.equippedMeleeWeaponId,
    'thrownWeaponId': equipment.equippedThrownWeaponId,
    'offHandWeaponId': equipment.equippedOffHandWeaponId,
    'rangedWeaponId': equipment.equippedRangedWeaponId,
    'ammunitionId': equipment.equippedAmmunitionId,
    'armorId': equipment.equippedArmorId,
    'shieldId': equipment.equippedShieldId,
    'bowInHands': equipment.isBowInHands,
  };

  _Json _classSelection(CharacterClassSelection selection) => {
    'additionalWeaponGroups': selection.additionalWeaponGroups
        .map((group) => group.name)
        .toList(),
    'powerSelections': selection.powerSelections,
  };

  _Json _language(CharacterLanguage language) => {
    'languageId': language.languageId,
    'sources': [
      for (final source in language.sources)
        {'type': source.type.name, 'id': source.id},
    ],
  };

  _Json _rollBackgroundBonus(CharacterRollBackgroundBonus bonus) => {
    'type': bonus.type.name,
    'attribute': bonus.attribute,
    'attributeBonus': bonus.attributeBonus,
    'focusId': bonus.focusId,
    'language': bonus.language,
    'weaponGroup': bonus.weaponGroup?.name,
    'fallbackFocusId': bonus.fallbackFocusId,
    'diceResults': bonus.diceResults,
  };

  _Json _talent(CharacterTalent talent) => {
    'talentId': talent.talentId,
    'level': talent.level.name,
    'source': {'type': talent.source.type.name, 'id': talent.source.id},
  };

  _Json? _health(CharacterHealth? health) {
    if (health == null) return null;

    return {
      'baseHealth': health.baseHealth,
      'levels': [
        for (final level in health.levels)
          {
            'level': level.level,
            'constitution': level.constitution,
            'roll': level.roll,
          },
      ],
    };
  }

  _Json? _mana(CharacterMana? mana) {
    if (mana == null) return null;

    return {
      'baseMana': mana.baseMana,
      'levels': [
        for (final level in mana.levels)
          {'level': level.level, 'magic': level.magic, 'roll': level.roll},
      ],
    };
  }

  // -- Reading --------------------------------------------------------------

  Character _readCharacter(_Json json, int fileVersion) {
    final creationStepId = json['creationStep'] as String?;
    final creationStep = CharacterCreationStep.fromId(creationStepId);

    if (creationStepId != null && creationStep == null) {
      throw FormatException('Unknown creation step: $creationStepId.');
    }

    final inventory = _readInventory(_map(json['inventory']));

    final character = Character(
      id: json['id'] as String,
      status: _enum(CharacterStatus.values, json['status']),
      creationStep: creationStep,
      info: _readInfo(_map(json['info'])),
      level: json['level'] as int?,
      unspentAdvances: json['unspentAdvances'] as int? ?? 0,
      attributes: _list(json['attributes'], _readAttribute),
      combat: _readCombat(_map(json['combat'])),
      inventory: inventory,
      equipment: _readEquipment(_map(json['equipment']), inventory),
      money: CharacterMoney(totalCopperCoins: json['money'] as int? ?? 0),
      classSelection: _readClassSelection(_map(json['classSelection'])),
      weaponProficiencies: fileVersion < 2
          ? const []
          : _list(json['weaponProficiencies'], _readWeaponProficiency),
      languages: _list(json['languages'], _readLanguage),
      rollBackgroundBonuses: _list(
        json['rollBackgroundBonuses'],
        _readRollBackgroundBonus,
      ),
      talents: _list(json['talents'], _readTalent),
      // Missing in files exported before the choice of talent focuses.
      talentFocusIds: {
        if (json['talentFocusIds'] case final Map<String, dynamic> chosen)
          for (final MapEntry(:key, :value) in chosen.entries)
            key: _strings(value),
      },
      spellIds: _strings(json['spellIds']),
      // Missing in files exported before favourite stunts.
      favoriteStuntIds: _strings(json['favoriteStuntIds']),
      startingMoneyRoll: json['startingMoneyRoll'] as int?,
      startingWeaponIds: _strings(json['startingWeaponIds']),
      health: _readHealth(json['health']),
      mana: _readMana(json['mana']),
    );

    if (fileVersion >= 2) return character;

    return character.copyWith(
      weaponProficiencies: CharacterClassService.withSources(
        character,
        _enumList(WeaponGroup.values, json['weaponProficiencies']),
      ),
    );
  }

  CharacterWeaponProficiency _readWeaponProficiency(_Json json) {
    final source = _map(json['source']);

    return CharacterWeaponProficiency(
      group: _enum(WeaponGroup.values, json['group']),
      source: CharacterWeaponProficiencySource(
        type: _enum(
          CharacterWeaponProficiencySourceType.values,
          source['type'],
        ),
        id: source['id'] as String,
      ),
    );
  }

  CharacterInfo _readInfo(_Json json) {
    final homeCountyId = json['homeCounty'] as String?;
    final avatar = json['avatar'] as String?;

    return CharacterInfo(
      name: json['name'] as String? ?? '',
      backgroundId: json['backgroundId'] as String? ?? '',
      homeCounty: homeCountyId == null
          ? null
          : HomeCounty.values.firstWhere(
              (county) => county.id == homeCountyId,
              orElse: () =>
                  throw FormatException('Unknown home county: $homeCountyId.'),
            ),
      additionalBenefit: json['additionalBenefit'] as String? ?? '',
      characterClassId: json['characterClassId'] as String? ?? '',
      backgroundBonusAttribute:
          json['backgroundBonusAttribute'] as String? ?? '',
      backgroundBonusFocus: json['backgroundBonusFocus'] as String? ?? '',
      backgroundCaste: json['backgroundCaste'] as String? ?? '',
      backgroundBonusLanguages: _strings(json['backgroundBonusLanguages']),
      age: json['age'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      weight: json['weight'] as String? ?? '',
      height: json['height'] as String? ?? '',
      appearance: json['appearance'] as String? ?? '',
      experience: json['experience'] as String? ?? '',
      avatarBytes: avatar == null ? null : base64Decode(avatar),
      race: json['race'] as String? ?? '',
      goals: json['goals'] as String? ?? '',
      relationships: json['relationships'] as String? ?? '',
      // Files saved before notes were kept have none.
      notes: json['notes'] as String? ?? '',
      isGreyWarden: json['isGreyWarden'] as bool? ?? false,
      isTranquil: json['isTranquil'] as bool? ?? false,
    );
  }

  CharacterAttribute _readAttribute(_Json json) {
    return CharacterAttribute(
      name: json['name'] as String,
      baseValue: json['baseValue'] as int?,
      bonuses: {
        for (final entry in _map(
          json['bonuses'] ?? const <String, dynamic>{},
        ).entries)
          entry.key: entry.value as int,
      },
      customValue: json['customValue'] as int?,
      focuses: _list(json['focuses'], _readFocus),
      advanceProgress: json['advanceProgress'] as int? ?? 0,
    );
  }

  CharacterFocusAssignment _readFocus(_Json json) {
    final source = _map(json['source']);

    return CharacterFocusAssignment(
      focusId: json['focusId'] as String,
      source: CharacterFocusSource(
        type: _enum(CharacterFocusSourceType.values, source['type']),
        id: source['id'] as String,
      ),
      isImproved: json['isImproved'] as bool? ?? false,
    );
  }

  CharacterCombat _readCombat(_Json json) {
    return CharacterCombat(
      // A new key: the old 'shieldActive' was off by default and meant that
      // the character had a shield at all, which equipment now tells.
      shieldActive: json['shieldInUse'] as bool? ?? true,
      maxHealth: json['maxHealth'] as int? ?? 30,
      currentHealth: json['currentHealth'] as int? ?? 30,
      maxMana: json['maxMana'] as int?,
      currentMana: json['currentMana'] as int?,
      bonusHealth: json['bonusHealth'] as int? ?? 0,
      bonusMana: json['bonusMana'] as int? ?? 0,
      damageTaken: json['damageTaken'] as int?,
      includeArmor: json['includeArmor'] as bool? ?? true,
      penetratingDamage: json['penetratingDamage'] as bool? ?? false,
      isMounted: json['isMounted'] as bool? ?? false,
      isProne: json['isProne'] as bool? ?? false,
      dyingRoundsPassed: json['dyingRoundsPassed'] as int? ?? 0,
      effects: _list(
        json['effects'] ?? const [],
        (_Json effect) => CombatEffect(
          _enum(CombatEffectKind.values, effect['kind']),
          amount: effect['amount'] as int? ?? 1,
          isFromEarlierTurn: effect['isFromEarlierTurn'] as bool? ?? false,
        ),
      ),
      spells: _list(
        json['spells'] ?? const [],
        (_Json spell) => ActiveSpell(
          spellId: spell['spellId'] as String,
          step: spell['step'] as int? ?? 0,
          onSelf: spell['onSelf'] as bool? ?? true,
          roundsLeft: spell['roundsLeft'] as int?,
          upkeep: spell['upkeep'] as int?,
          extensionsLeft: spell['extensionsLeft'] as int?,
          endsWithEncounter: spell['endsWithEncounter'] as bool? ?? false,
          isOfMinutes: spell['isOfMinutes'] as bool? ?? false,
          castId: spell['castId'] as String?,
          isOnMap: spell['isOnMap'] as bool? ?? false,
        ),
      ),
      isInEncounter: json['isInEncounter'] as bool? ?? false,
      majorActionsUsed: json['majorActionsUsed'] as int? ?? 0,
      minorActionsUsed: json['minorActionsUsed'] as int? ?? 0,
      hasHalfMoveLeft: json['hasHalfMoveLeft'] as bool? ?? false,
      metersLeft: json['metersLeft'] as int? ?? 0,
      runMetersLeft: json['runMetersLeft'] as int? ?? 0,
      metersPaid: json['metersPaid'] as int? ?? 0,
      runMetersPaid: json['runMetersPaid'] as int? ?? 0,
      canMoveBecomeRun: json['canMoveBecomeRun'] as bool? ?? false,
      unloadedWeaponIds: {
        ...(json['unloadedWeaponIds'] as List? ?? const []).cast<String>(),
      },
      // Missing in files exported before combat numbers could be changed.
      customValues: {
        for (final MapEntry(:key, :value)
            in (json['customValues'] as Map? ?? const {}).entries)
          _enum(CombatStat.values, key): value as int,
      },
    );
  }

  CharacterInventory _readInventory(_Json json) {
    return CharacterInventory(
      meleeWeapons: _list(json['meleeWeapons'], _readMeleeWeapon),
      rangedWeapons: _list(json['rangedWeapons'], _readRangedWeapon),
      ammunitionStorage: AmmunitionStorage(
        stacks: _list(json['ammunition'], _readAmmunitionStack),
      ),
      miscellaneousItems: _list(
        json['miscellaneousItems'],
        _readMiscellaneousItem,
      ),
      armors: _list(json['armors'], _readArmor),
      shields: _list(json['shields'], _readShield),
    );
  }

  MeleeWeapon _readMeleeWeapon(_Json json) {
    return MeleeWeapon(
      id: json['id'] as String,
      catalogId: json['catalogId'] as String?,
      name: json['name'] as String,
      attackBonus: json['attackBonus'] as int,
      damageDice: json['damageDice'] as int,
      damageModifier: json['damageModifier'] as int,
      details: json['details'] as String? ?? '',
      isTwoHanded: json['isTwoHanded'] as bool? ?? false,
      weaponGroup: _enumOrNull(WeaponGroup.values, json['weaponGroup']),
      mainAttribute: _enumOrNull(WeaponAttribute.values, json['mainAttribute']),
      minStrength: json['minStrength'] as int?,
      cost: json['cost'] as int?,
      isMageWeapon: json['isMageWeapon'] as bool? ?? false,
      strikeType: _readStrikeType(json),
    );
  }

  // In files saved before strike types, weapons from the catalog take the
  // type of their catalog entry.
  StrikeType? _readStrikeType(_Json json) {
    if (json.containsKey('strikeType')) {
      return _enumOrNull(StrikeType.values, json['strikeType']);
    }

    final catalogId = json['catalogId'];
    for (final weapon in EquipmentCatalog.meleeWeapons) {
      if (weapon.catalogId == catalogId) return weapon.strikeType;
    }
    return null;
  }

  RangedWeapon _readRangedWeapon(_Json json) {
    return RangedWeapon(
      id: json['id'] as String,
      catalogId: json['catalogId'] as String?,
      name: json['name'] as String,
      attackBonus: json['attackBonus'] as int,
      damageDice: json['damageDice'] as int,
      damageModifier: json['damageModifier'] as int,
      shortRange: json['shortRange'] as int,
      longRange: json['longRange'] as int,
      reload: _enum(ReloadAction.values, json['reload']),
      ammunitionType: _enumOrNull(
        AmmunitionType.values,
        json['ammunitionType'],
      ),
      details: json['details'] as String? ?? '',
      isTwoHanded: json['isTwoHanded'] as bool? ?? false,
      weaponGroup: _enumOrNull(WeaponGroup.values, json['weaponGroup']),
      mainAttribute: _enumOrNull(WeaponAttribute.values, json['mainAttribute']),
      minStrength: json['minStrength'] as int?,
      cost: json['cost'] as int?,
    );
  }

  AmmunitionStack _readAmmunitionStack(_Json json) {
    return AmmunitionStack(
      id: json['id'] as String,
      ammunition: Ammunition(
        catalogId: json['catalogId'] as String?,
        name: json['name'] as String,
        details: json['details'] as String? ?? '',
        type: _enumOrNull(AmmunitionType.values, json['type']),
      ),
      quantity: json['quantity'] as int,
      purchasedQuantity: json['purchasedQuantity'] as int? ?? 0,
    );
  }

  MiscellaneousItem _readMiscellaneousItem(_Json json) {
    return MiscellaneousItem(
      id: json['id'] as String,
      catalogId: json['catalogId'] as String?,
      name: json['name'] as String,
      quantity: json['quantity'] as int? ?? 1,
      cost: json['cost'] as int?,
      details: json['details'] as String? ?? '',
    );
  }

  Armor _readArmor(_Json json) {
    return Armor(
      id: json['id'] as String,
      catalogId: json['catalogId'] as String?,
      name: json['name'] as String,
      armorRating: json['armorRating'] as int,
      armorPenalty: json['armorPenalty'] as int,
      strain: json['strain'] as int? ?? 0,
      cost: json['cost'] as int,
      details: json['details'] as String? ?? '',
      type: _readArmorType(json),
    );
  }

  // Files saved before armour types only tell plate armour apart. Other
  // armour from the catalog takes the type of its catalog entry, and armour
  // the player made counts as mail.
  ArmorType _readArmorType(_Json json) {
    final type = json['type'];
    if (type != null) return _enum(ArmorType.values, type);
    if (json['isPlate'] == true) return ArmorType.plate;

    final catalogId = json['catalogId'];
    for (final armor in EquipmentCatalog.armors) {
      if (armor.catalogId == catalogId) return armor.type;
    }
    return ArmorType.mail;
  }

  Shield _readShield(_Json json) {
    return Shield(
      id: json['id'] as String,
      catalogId: json['catalogId'] as String?,
      name: json['name'] as String,
      defenseBonus: json['defenseBonus'] as int,
      cost: json['cost'] as int,
      details: json['details'] as String? ?? '',
    );
  }

  CharacterEquipment _readEquipment(_Json json, CharacterInventory inventory) {
    final equipment = CharacterEquipment(
      equippedMeleeWeaponId: json['meleeWeaponId'] as String?,
      equippedThrownWeaponId: json['thrownWeaponId'] as String?,
      // Missing in files exported before the off hand.
      equippedOffHandWeaponId: json['offHandWeaponId'] as String?,
      equippedRangedWeaponId: json['rangedWeaponId'] as String?,
      equippedAmmunitionId: json['ammunitionId'] as String?,
      equippedArmorId: json['armorId'] as String?,
      equippedShieldId: json['shieldId'] as String?,
      isBowInHands: json['bowInHands'] as bool? ?? false,
    );

    // Missing in files exported before the bow got a slot of its own.
    return json.containsKey('bowInHands')
        ? equipment
        : _upgradeRangedSlot(equipment, inventory);
  }

  // A thrown weapon used to share the slot of the bow. It goes to the main
  // hand when that is free, otherwise back to the inventory. A character with
  // a bow and nothing in the main hand has it drawn.
  CharacterEquipment _upgradeRangedSlot(
    CharacterEquipment equipment,
    CharacterInventory inventory,
  ) {
    final weapon = inventory.rangedWeapons
        .where((weapon) => weapon.id == equipment.equippedRangedWeaponId)
        .firstOrNull;
    if (weapon == null) return equipment;

    final isMainHandFree = equipment.equippedMeleeWeaponId == null;

    return weapon.isThrown
        ? equipment.copyWith(
            equippedThrownWeaponId: isMainHandFree ? weapon.id : null,
            clearEquippedRangedWeaponId: true,
          )
        : equipment.copyWith(isBowInHands: isMainHandFree);
  }

  CharacterClassSelection _readClassSelection(_Json json) {
    return CharacterClassSelection(
      additionalWeaponGroups: _enumList(
        WeaponGroup.values,
        json['additionalWeaponGroups'],
      ),
      powerSelections: {
        for (final entry in _map(
          json['powerSelections'] ?? const <String, dynamic>{},
        ).entries)
          entry.key: _strings(entry.value),
      },
    );
  }

  CharacterLanguage _readLanguage(_Json json) {
    return CharacterLanguage(
      languageId: json['languageId'] as String,
      sources: _list(
        json['sources'],
        (_Json source) => CharacterLanguageSource(
          type: _enum(CharacterLanguageSourceType.values, source['type']),
          id: source['id'] as String,
        ),
      ),
    );
  }

  CharacterRollBackgroundBonus _readRollBackgroundBonus(_Json json) {
    final diceResults = _list(json['diceResults'], (int result) => result);

    return switch (_enum(
      CharacterRollBackgroundBonusType.values,
      json['type'],
    )) {
      CharacterRollBackgroundBonusType.attribute =>
        CharacterRollBackgroundBonus.attribute(
          attribute: json['attribute'] as String,
          bonus: json['attributeBonus'] as int,
          diceResults: diceResults,
        ),
      CharacterRollBackgroundBonusType.focus =>
        CharacterRollBackgroundBonus.focus(
          focusId: json['focusId'] as String,
          diceResults: diceResults,
        ),
      CharacterRollBackgroundBonusType.language =>
        CharacterRollBackgroundBonus.language(
          language: json['language'] as String,
          diceResults: diceResults,
        ),
      CharacterRollBackgroundBonusType.weaponProficiency =>
        CharacterRollBackgroundBonus.weaponProficiency(
          weaponGroup: _enum(WeaponGroup.values, json['weaponGroup']),
          fallbackFocusId: json['fallbackFocusId'] as String?,
          diceResults: diceResults,
        ),
    };
  }

  CharacterTalent _readTalent(_Json json) {
    final source = _map(json['source']);

    return CharacterTalent(
      talentId: json['talentId'] as String,
      level: _enum(TalentLevel.values, json['level']),
      source: CharacterTalentSource(
        type: _enum(CharacterTalentSourceType.values, source['type']),
        id: source['id'] as String,
      ),
    );
  }

  CharacterHealth? _readHealth(Object? value) {
    if (value == null) return null;

    final json = _map(value);

    return CharacterHealth(
      baseHealth: json['baseHealth'] as int,
      levels: _list(
        json['levels'],
        (_Json level) => CharacterHealthLevel(
          level: level['level'] as int,
          constitution: level['constitution'] as int,
          roll: level['roll'] as int?,
        ),
      ),
    );
  }

  CharacterMana? _readMana(Object? value) {
    if (value == null) return null;

    final json = _map(value);

    return CharacterMana(
      baseMana: json['baseMana'] as int,
      levels: _list(
        json['levels'],
        (_Json level) => CharacterManaLevel(
          level: level['level'] as int,
          magic: level['magic'] as int,
          roll: level['roll'] as int,
        ),
      ),
    );
  }

  // -- Helpers --------------------------------------------------------------

  static _Json _map(Object? value) {
    if (value is Map<String, dynamic>) return value;

    throw FormatException('Expected an object, got $value.');
  }

  // Reads a list, null as empty. [read] gets each element as T.
  static List<R> _list<T, R>(Object? value, R Function(T element) read) {
    if (value == null) return [];

    if (value is! List) throw FormatException('Expected a list, got $value.');

    return [for (final element in value) read(element as T)];
  }

  static List<String> _strings(Object? value) {
    return _list(value, (String element) => element);
  }

  static T _enum<T extends Enum>(List<T> values, Object? name) {
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw FormatException('Unknown value: $name.'),
    );
  }

  static T? _enumOrNull<T extends Enum>(List<T> values, Object? name) {
    return name == null ? null : _enum(values, name);
  }

  static List<T> _enumList<T extends Enum>(List<T> values, Object? names) {
    return _list(names, (Object? name) => _enum(values, name));
  }
}
