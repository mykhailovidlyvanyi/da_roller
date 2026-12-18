//test/services/reroll_service_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/equipment_catalog.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/reroll_offer.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/reroll_service.dart';

import '../helpers/talents.dart';

void main() {
  RerollOffer? offer(
    String talentId,
    TalentLevel level,
    DiceRollSubject? subject, {
    List<String> focusIds = const [],
    int? targetNumber,
    bool isReroll = false,
  }) {
    final roll = DiceRoll(
      type: DiceRollType.attribute,
      diceCount: 3,
      targetNumber: targetNumber,
      subject: subject,
    );

    return RerollService.offerFor(
      Character(
        talents: talentUpTo(talentId, level),
        attributes: [
          CharacterAttribute(
            name: 'DEXTERITY',
            baseValue: 2,
            focuses: [
              for (final id in focusIds) CharacterFocusAssignment.manual(id),
            ],
          ),
        ],
      ),
      DiceRollResult(
        roll: isReroll ? roll.asReroll() : roll,
        diceResults: const [3, 3, 4],
      ),
    );
  }

  const novice = TalentLevel.novice;
  const expert = TalentLevel.expert;
  const master = TalentLevel.master;

  FocusRollSubject focus(String attribute, String id) =>
      FocusRollSubject(attributeName: attribute, focusId: id);

  test('every rank lets reroll its own failed test', () {
    for (final (talentId, level, attribute, focusId) in [
      ('scouting', novice, 'DEXTERITY', 'dexterity_stealth'),
      ('scouting', master, 'PERCEPTION', 'perception_seeing'),
      ('thievery', novice, 'DEXTERITY', 'dexterity_lock_picking'),
      ('thievery', expert, 'DEXTERITY', 'dexterity_traps'),
      ('thievery', master, 'PERCEPTION', 'perception_searching'),
      ('riding', master, 'DEXTERITY', 'dexterity_riding'),
      ('oratory', novice, 'COMMUNICATION', 'communication_persuasion'),
    ]) {
      final found = offer(talentId, level, focus(attribute, focusId));

      expect(found?.talentId, talentId, reason: focusId);
      expect(found?.onlyIfFailed, isTrue);
    }

    expect(
      offer('thievery', novice, focus('DEXTERITY', 'dexterity_traps')),
      isNull,
    );
  });

  test('a success and a reroll cannot be rerolled', () {
    final stealth = focus('DEXTERITY', 'dexterity_stealth');

    expect(offer('scouting', novice, stealth, targetNumber: 10), isNull);
    expect(offer('scouting', novice, stealth, targetNumber: 11), isNotNull);
    expect(offer('scouting', novice, stealth, isReroll: true), isNull);
  });

  test('a test of the attribute alone names the focuses the hero lacks', () {
    const dexterity = AttributeRollSubject('DEXTERITY');

    final both = offer('thievery', master, dexterity)!;
    expect(both.sources.map((source) => source.focusId), [
      'dexterity_lock_picking',
      'dexterity_traps',
    ]);

    expect(
      offer(
        'scouting',
        novice,
        dexterity,
        focusIds: const ['dexterity_stealth'],
      ),
      isNull,
    );
    expect(
      offer('scouting', novice, const AttributeRollSubject('STRENGTH')),
      isNull,
    );
  });

  test('a Master rerolls initiative, Mana and two-handed damage whatever the '
      'result', () {
    DamageRollSubject damage(String id) => DamageRollSubject(
      weaponName: id,
      weapon: EquipmentCatalog.meleeWeapons.firstWhere(
        (weapon) => weapon.catalogId == id,
      ),
    );

    for (final (talentId, subject) in <(String, DiceRollSubject)>[
      ('quick_reflexes', const InitiativeRollSubject()),
      ('quick_reflexes', focus('DEXTERITY', 'dexterity_initiative')),
      ('spirit_magic', const RestManaRollSubject()),
      ('two_handed_style', damage('greatsword')),
    ]) {
      expect(offer(talentId, master, subject)?.onlyIfFailed, isFalse);
      expect(offer(talentId, expert, subject), isNull);
    }

    expect(offer('two_handed_style', master, damage('longsword')), isNull);
  });
}
