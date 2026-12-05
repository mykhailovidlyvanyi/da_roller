// test/services/character_roll_bonus_fallback_focus_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/background/character_roll_background_bonus_tables.dart';
import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_class_selection.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/character/character_focus_source.dart';
import 'package:da_roller/models/character/character_info.dart';
import 'package:da_roller/services/character_background_service.dart';
import 'package:da_roller/services/character_class_service.dart';

const _lightBladesFocusId = 'dexterity_light_blades';

// A human Orlesian Exile who rolled 10: the Light Blades weapon group,
// or the Dexterity (Light Blades) Focus when the class already grants it.
Character _exileWithLightBladesRoll() {
  final entry = findCharacterRollBackgroundBonusEntry(
    raceId: 'human',
    backgroundId: 'orlesian_exile',
    diceSum: 10,
  )!;

  return CharacterBackgroundService.addRollBonus(
    Character(
      info: const CharacterInfo(
        race: 'human',
        gender: 'male',
        backgroundId: 'orlesian_exile',
      ),
    ),
    entry.createBonus([4, 6]),
  );
}

Character _withClass(
  Character character,
  String classId, {
  List<WeaponGroup> additionalWeaponGroups = const [],
}) {
  return CharacterClassService.withUpdatedWeaponProficiencies(
    character.copyWith(
      info: character.info.copyWith(characterClassId: classId),
      classSelection: CharacterClassSelection(
        additionalWeaponGroups: additionalWeaponGroups,
      ),
    ),
  );
}

List<CharacterFocusAssignment> _lightBladesFocuses(Character character) {
  return [
    for (final attribute in character.attributes)
      ...attribute.focuses.where(
        (focus) => focus.focusId == _lightBladesFocusId,
      ),
  ];
}

void main() {
  group('Roll bonus fallback Focus', () {
    test('the Orlesian Exile Light Blades roll has a fallback Focus', () {
      final bonus = _exileWithLightBladesRoll().rollBackgroundBonuses.single;

      expect(bonus.weaponGroup, WeaponGroup.lightBlades);
      expect(bonus.fallbackFocusId, _lightBladesFocusId);
    });

    test('grants the weapon group while no class is selected', () {
      final character = _exileWithLightBladesRoll();

      expect(character.weaponProficiencies, contains(WeaponGroup.lightBlades));
      expect(_lightBladesFocuses(character), isEmpty);
    });

    test('grants the Focus to a Rogue, who already has Light Blades', () {
      final character = _withClass(_exileWithLightBladesRoll(), 'rogue');

      final focus = _lightBladesFocuses(character).single;

      expect(focus.source.type, CharacterFocusSourceType.background);
      expect(
        focus.source.id,
        '${CharacterBackgroundService.rollBonusKeyPrefix}1',
      );
      expect(
        character.attributes
            .firstWhere((attribute) => attribute.focuses.contains(focus))
            .name
            .toLowerCase(),
        'dexterity',
      );
      expect(
        character.weaponProficiencies.where(
          (group) => group == WeaponGroup.lightBlades,
        ),
        hasLength(1),
      );
    });

    test('grants the weapon group to a Warrior without Light Blades', () {
      final character = _withClass(
        _exileWithLightBladesRoll(),
        'warrior',
        additionalWeaponGroups: [WeaponGroup.bows],
      );

      expect(character.weaponProficiencies, contains(WeaponGroup.lightBlades));
      expect(_lightBladesFocuses(character), isEmpty);
    });

    test('follows the Warrior selecting and deselecting Light Blades', () {
      final selected = _withClass(
        _exileWithLightBladesRoll(),
        'warrior',
        additionalWeaponGroups: [WeaponGroup.lightBlades],
      );

      expect(_lightBladesFocuses(selected), hasLength(1));

      final deselected = _withClass(
        selected,
        'warrior',
        additionalWeaponGroups: [WeaponGroup.bows],
      );

      expect(_lightBladesFocuses(deselected), isEmpty);
      expect(deselected.weaponProficiencies, contains(WeaponGroup.lightBlades));
    });

    test('follows class changes and the class being cleared', () {
      final rogue = _withClass(_exileWithLightBladesRoll(), 'rogue');
      final warrior = _withClass(rogue, 'warrior');
      final rogueAgain = _withClass(warrior, 'rogue');
      final noClass = _withClass(rogueAgain, '');

      expect(_lightBladesFocuses(rogue), hasLength(1));
      expect(_lightBladesFocuses(warrior), isEmpty);
      expect(_lightBladesFocuses(rogueAgain), hasLength(1));
      expect(_lightBladesFocuses(noClass), isEmpty);
      expect(noClass.weaponProficiencies, [WeaponGroup.lightBlades]);
    });

    test('keeps a Light Blades Focus granted by another source', () {
      final exile = _exileWithLightBladesRoll();
      const otherSource = CharacterFocusSource(
        type: CharacterFocusSourceType.characterClass,
        id: 'other',
      );

      final withOtherFocus = exile.copyWith(
        attributes: exile.attributes.map((attribute) {
          if (attribute.name.toLowerCase() != 'dexterity') return attribute;

          return attribute.copyWith(
            focuses: [
              ...attribute.focuses,
              const CharacterFocusAssignment(
                focusId: _lightBladesFocusId,
                source: otherSource,
              ),
            ],
          );
        }).toList(),
      );

      final rogue = _withClass(withOtherFocus, 'rogue');
      final warrior = _withClass(rogue, 'warrior');

      expect(_lightBladesFocuses(rogue).single.source, otherSource);
      expect(_lightBladesFocuses(warrior).single.source, otherSource);
    });
  });
}
