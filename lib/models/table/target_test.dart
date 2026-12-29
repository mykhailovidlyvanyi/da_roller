//lib/models/table/target_test.dart

import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';

// A token on one side of a test between characters: a hero, or a copy of an
// NPC, whose tests the game master rolls.
class TestParty {
  // The character of a hero token; null for an NPC. Copies of one NPC make
  // their own tests, so only [tokenId] tells them apart.
  final String? characterId;

  // The label of the token at the time of the request.
  final String name;
  final String tokenId;

  const TestParty({
    this.characterId,
    required this.name,
    required this.tokenId,
  });

  bool get isNpc => characterId == null;

  // Tells the characters apart: a hero stays the same with another token.
  String get actorId => characterId ?? tokenId;

  RollTarget get rollTarget =>
      RollTarget(name: name, tokenId: tokenId, characterId: characterId);

  @override
  bool operator ==(Object other) =>
      other is TestParty &&
      other.characterId == characterId &&
      other.name == name &&
      other.tokenId == tokenId;

  @override
  int get hashCode => Object.hash(characterId, name, tokenId);
}

// Who acts, such as the caster of a spell, and who the action is made on.
enum TestSide {
  initiator,
  target;

  TestSide get other => this == initiator ? target : initiator;
}

// What the test of the target is made against.
sealed class TestDifficulty {
  const TestDifficulty();
}

// The target alone rolls, against [targetNumber], such as a spellpower.
class TestAgainst extends TestDifficulty {
  final int targetNumber;

  const TestAgainst(this.targetNumber);

  @override
  bool operator ==(Object other) =>
      other is TestAgainst && other.targetNumber == targetNumber;

  @override
  int get hashCode => targetNumber.hashCode;
}

// Both roll, the initiator one of [initiatorFocusIds], and the higher result
// wins.
class TestOpposed extends TestDifficulty {
  final List<String> initiatorFocusIds;

  const TestOpposed(this.initiatorFocusIds);

  @override
  bool operator ==(Object other) =>
      other is TestOpposed &&
      _sameList(other.initiatorFocusIds, initiatorFocusIds);

  @override
  int get hashCode => Object.hashAll(initiatorFocusIds);
}

// What the test is for, shown to the players.
sealed class TestSource {
  const TestSource();

  // The id of the spell in the spell catalog.
  String get spellId;
}

// The test against a spell, by its id in the spell catalog.
class SpellTestSource extends TestSource {
  @override
  final String spellId;

  // The name of a custom spell, which the catalog does not know.
  final String? spellName;

  // The Dragon Die of the casting roll, which some spells add to the damage.
  final int? castDragonDie;

  // The target is one the spell went on to after its first one, see
  // Spell.secondaryTargets.
  final bool isSecondary;

  const SpellTestSource(
    this.spellId, {
    this.spellName,
    this.castDragonDie,
    this.isSecondary = false,
  });

  @override
  bool operator ==(Object other) =>
      other is SpellTestSource &&
      other.spellId == spellId &&
      other.spellName == spellName &&
      other.castDragonDie == castDragonDie &&
      other.isSecondary == isSecondary;

  @override
  int get hashCode =>
      Object.hash(spellId, spellName, castDragonDie, isSecondary);
}

// The initiator asks the target for a test of one of [focusIds].
class TestRequest {
  final String id;
  final TestParty initiator;
  final TestParty target;
  final List<String> focusIds;
  final TestDifficulty difficulty;
  final TestSource source;

  const TestRequest({
    required this.id,
    required this.initiator,
    required this.target,
    required this.focusIds,
    required this.difficulty,
    required this.source,
  });

  bool get isOpposed => difficulty is TestOpposed;

  // Whether [side] rolls against the spellpower of the caster of a spell.
  bool isAgainstSpellpowerOf(TestSide side) =>
      side == TestSide.target &&
      source is SpellTestSource &&
      difficulty is TestAgainst;

  TestParty partyOf(TestSide side) =>
      side == TestSide.initiator ? initiator : target;

  // The sides that roll. The initiator of a test that is not opposed does not.
  List<TestSide> get rollingSides => [
    if (isOpposed) TestSide.initiator,
    TestSide.target,
  ];

  // The side the hero [characterId] rolls on, or null when they roll none: the
  // initiator of a test that is not opposed does not roll.
  TestSide? rollingSideOf(String characterId) {
    if (target.characterId == characterId) return TestSide.target;
    if (isOpposed && initiator.characterId == characterId) {
      return TestSide.initiator;
    }
    return null;
  }

  // The focuses [side] may roll.
  List<String> focusIdsOf(TestSide side) => switch (side) {
    TestSide.target => focusIds,
    TestSide.initiator => switch (difficulty) {
      TestOpposed(:final initiatorFocusIds) => initiatorFocusIds,
      TestAgainst() => const [],
    },
  };

  @override
  bool operator ==(Object other) =>
      other is TestRequest &&
      other.id == id &&
      other.initiator == initiator &&
      other.target == target &&
      _sameList(other.focusIds, focusIds) &&
      other.difficulty == difficulty &&
      other.source == source;

  @override
  int get hashCode => Object.hash(
    id,
    initiator,
    target,
    Object.hashAll(focusIds),
    difficulty,
    source,
  );
}

// The roll of one side and what it is made of, to settle a tie.
class TestRoll {
  // The dragon die of a 3d6 roll.
  static const int dragonDieIndex = 2;

  final RollRecord record;

  // The value of the attribute that was rolled, without penalties.
  final int attributeValue;

  // The bonus of the focus that was rolled: 0 for an attribute alone, 2, or 3
  // for an improved focus.
  final int focusBonus;

  // Whether the one who rolled may still make the roll again, see RerollService: when
  // it has lost the test, nothing comes of that yet.
  final bool canReroll;

  const TestRoll({
    required this.record,
    required this.attributeValue,
    this.focusBonus = 0,
    this.canReroll = false,
  });

  // This roll once it stands for good: as it is, or made again as [reroll].
  TestRoll settled({RollRecord? reroll}) => TestRoll(
    record: reroll ?? record,
    attributeValue: attributeValue,
    focusBonus: focusBonus,
  );

  int get total => record.total;

  int get dragonDie => record.diceResults.length > dragonDieIndex
      ? record.diceResults[dragonDieIndex]
      : record.diceResults.last;

  bool get hasFocus => focusBonus > 0;
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;

  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
