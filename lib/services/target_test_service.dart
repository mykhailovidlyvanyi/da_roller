//lib/services/target_test_service.dart

import 'package:collection/collection.dart';

import 'package:da_roller/data/focuses.dart';
import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_result.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/table/target_test.dart';

// What the attributes panel lights up for the tests a character has to make:
// the value of an attribute when they have none of its focuses the test
// allows, and the focuses they have.
class TestHighlight {
  static const none = TestHighlight();

  // CharacterAttribute.name of the attributes rolled alone.
  final Set<String> attributes;
  final Set<String> focusIds;

  const TestHighlight({this.attributes = const {}, this.focusIds = const {}});

  bool get isEmpty => attributes.isEmpty && focusIds.isEmpty;

  bool lightsValueOf(CharacterAttribute attribute) =>
      attributes.contains(attribute.name);

  bool lightsFocusOf(String focusId) => focusIds.contains(focusId);

  // The focus letter of the attribute opens a focus that is lit.
  bool lightsFocusLetterOf(CharacterAttribute attribute) =>
      attribute.focuses.any((focus) => focusIds.contains(focus.focusId));

  @override
  bool operator ==(Object other) =>
      other is TestHighlight &&
      const SetEquality<String>().equals(other.attributes, attributes) &&
      const SetEquality<String>().equals(other.focusIds, focusIds);

  @override
  int get hashCode => Object.hash(
    const SetEquality<String>().hash(attributes),
    const SetEquality<String>().hash(focusIds),
  );
}

// How a test stands.
sealed class TestOutcome {
  const TestOutcome();
}

// A side still has to roll.
class TestPending extends TestOutcome {
  const TestPending();
}

// All have rolled, but [side], who has lost, may still make their roll again. Nothing
// comes of the test until they have done so or given it up.
class TestRerollable extends TestOutcome {
  final TestSide side;

  const TestRerollable(this.side);

  @override
  bool operator ==(Object other) =>
      other is TestRerollable && other.side == side;

  @override
  int get hashCode => Object.hash(TestRerollable, side);
}

class TestWon extends TestOutcome {
  final TestSide winner;

  const TestWon(this.winner);

  @override
  bool operator ==(Object other) => other is TestWon && other.winner == winner;

  @override
  int get hashCode => winner.hashCode;
}

// An opposed test nothing settles: both roll again.
class TestTie extends TestOutcome {
  const TestTie();
}

class TargetTestService {
  TargetTestService._();

  // CharacterAttribute.name of the attribute of the focus, such as
  // CONSTITUTION, or null for a focus the catalog does not know.
  static String? attributeOf(String focusId) => focuses
      .firstWhereOrNull((focus) => focus.id == focusId)
      ?.attribute
      .toUpperCase();

  static bool _hasFocus(List<CharacterAttribute> attributes, String focusId) =>
      attributes.any(
        (attribute) =>
            attribute.focuses.any((focus) => focus.focusId == focusId),
      );

  // What to light up for a test of one of [focusIds].
  static TestHighlight highlightOf(
    List<String> focusIds,
    List<CharacterAttribute> attributes,
  ) {
    final lit = <String>{};
    final alone = <String>{};

    for (final focusId in focusIds) {
      if (_hasFocus(attributes, focusId)) {
        lit.add(focusId);
      } else if (attributeOf(focusId) case final attribute?) {
        alone.add(attribute);
      }
    }

    return TestHighlight(attributes: alone, focusIds: lit);
  }

  // Both highlights at once, for a character with several tests to make.
  static TestHighlight merge(Iterable<TestHighlight> highlights) =>
      TestHighlight(
        attributes: {for (final h in highlights) ...h.attributes},
        focusIds: {for (final h in highlights) ...h.focusIds},
      );

  // Whether [roll] is a test of one of [focusIds]: the focus itself, or the
  // attribute of a focus the character does not have. With the focus, the
  // attribute alone is not: it would lose its bonus.
  static bool matches(
    DiceRoll roll,
    List<String> focusIds,
    List<CharacterAttribute> attributes,
  ) {
    if (roll.type != DiceRollType.attribute) return false;

    final highlight = highlightOf(focusIds, attributes);

    return switch (roll.subject) {
      FocusRollSubject(:final focusId) => highlight.focusIds.contains(focusId),
      AttributeRollSubject(:final attributeName) =>
        highlight.attributes.contains(attributeName),
      _ => false,
    };
  }

  // [roll] made as the test of [side]: against the other side and, when the
  // target rolls against a number, against that number.
  static DiceRoll asTestRoll(
    DiceRoll roll,
    TestRequest request,
    TestSide side,
  ) {
    final made = roll.withTarget(request.partyOf(side.other).rollTarget);

    return switch (request.difficulty) {
      TestAgainst(:final targetNumber) => made.withTargetNumber(targetNumber),
      TestOpposed() => made,
    };
  }

  // The roll of a side as the other devices get it.
  static TestRoll testRollOf(
    DiceRollResult result,
    RollRecord record,
    List<CharacterAttribute> attributes, {
    required bool canReroll,
  }) {
    final (attributeName, focusBonus) = switch (result.roll.subject) {
      FocusRollSubject(:final attributeName) => (
        attributeName,
        result.roll.extraModifier ?? 0,
      ),
      AttributeRollSubject(:final attributeName) => (attributeName, 0),
      _ => (null, 0),
    };
    final attributeValue =
        attributes
            .firstWhereOrNull((attribute) => attribute.name == attributeName)
            ?.value ??
        0;

    return TestRoll(
      record: record,
      attributeValue: attributeValue,
      focusBonus: focusBonus,
      canReroll: canReroll,
    );
  }

  // Who won the test from the rolls made so far. The target of a test against
  // a number wins by equalling or beating it. In an opposed test the higher
  // total wins; on a tie the higher dragon die, then having a focus, then the
  // higher focus (an improved one), then the higher attribute. When all of
  // them are equal both roll again.
  static TestOutcome outcomeOf(
    TestRequest request,
    Map<TestSide, TestRoll> rolls,
  ) {
    final target = rolls[TestSide.target];

    switch (request.difficulty) {
      case TestAgainst(:final targetNumber):
        if (target == null) return const TestPending();
        return _wonBy(
          target.total >= targetNumber ? TestSide.target : TestSide.initiator,
          rolls,
        );
      case TestOpposed():
        final initiator = rolls[TestSide.initiator];
        if (target == null || initiator == null) return const TestPending();

        final comparisons = [
          target.total.compareTo(initiator.total),
          target.dragonDie.compareTo(initiator.dragonDie),
          _compareBool(target.hasFocus, initiator.hasFocus),
          target.focusBonus.compareTo(initiator.focusBonus),
          target.attributeValue.compareTo(initiator.attributeValue),
        ];
        final first = comparisons.firstWhereOrNull((result) => result != 0);

        if (first == null) return const TestTie();
        return _wonBy(first > 0 ? TestSide.target : TestSide.initiator, rolls);
    }
  }

  static TestOutcome _wonBy(TestSide winner, Map<TestSide, TestRoll> rolls) =>
      rolls[winner.other]?.canReroll ?? false
      ? TestRerollable(winner.other)
      : TestWon(winner);

  static int _compareBool(bool a, bool b) => a == b ? 0 : (a ? 1 : -1);
}
