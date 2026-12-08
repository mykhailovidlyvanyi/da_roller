//test/widgets/character/attributes/attribute_animation_controller_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/character/character_attribute.dart';
import 'package:da_roller/models/character/character_focus_assignment.dart';
import 'package:da_roller/widgets/character/attributes/attribute_animation_controller.dart';

void main() {
  late AttributeAnimationController controller;

  setUp(() {
    controller = AttributeAnimationController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('AttributeAnimationController', () {
    test('detects base value addition', () {
      final previous = [const CharacterAttribute(name: 'Strength')];

      final updated = [
        const CharacterAttribute(name: 'Strength', baseValue: 3),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.valueAdded, isTrue);
      expect(animation.hasValueRemoval, isFalse);
      expect(animation.hasFocusRemoval, isFalse);
    });

    test('detects background bonus addition', () {
      final previous = [
        const CharacterAttribute(name: 'Strength', baseValue: 3),
      ];

      final updated = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background': 2},
        ),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.valueAdded, isTrue);
    });

    test('detects background bonus increase', () {
      final previous = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background': 1},
        ),
      ];

      final updated = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background': 2},
        ),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.valueAdded, isTrue);
    });

    test('detects a level advance and its removal', () {
      const before = [CharacterAttribute(name: 'Strength', baseValue: 3)];
      const after = [
        CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'level_2': 1},
        ),
      ];

      controller.update(before, after);

      expect(controller.animationFor('Strength')!.valueAdded, isTrue);

      controller.update(after, before);

      final removal = controller.animationFor('Strength')!;
      expect(removal.hasValueRemoval, isTrue);
      expect(removal.removedValue, 4);
    });

    test('detects background bonus removal and preserves previous value', () {
      final previous = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background': 2, 'equipment': 1},
        ),
      ];

      final updated = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'equipment': 1},
        ),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.hasValueRemoval, isTrue);
      expect(animation.removedValue, 6);
      expect(animation.valueAdded, isFalse);
    });

    test('detects a background roll bonus addition', () {
      final previous = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background': 1},
        ),
      ];

      final updated = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background': 1, 'background_roll_1': 1},
        ),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.valueAdded, isTrue);
      expect(animation.hasValueRemoval, isFalse);
    });

    test('detects background roll bonus removal and preserves value', () {
      final previous = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background_roll_1': 1, 'background_roll_2': 1},
        ),
      ];

      final updated = [
        const CharacterAttribute(name: 'Strength', baseValue: 3),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.hasValueRemoval, isTrue);
      expect(animation.removedValue, 5);
      expect(animation.valueAdded, isFalse);
    });

    test('does not animate unrelated bonus changes', () {
      final previous = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'equipment': 1},
        ),
      ];

      final updated = [
        const CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'equipment': 2},
        ),
      ];

      controller.update(previous, updated);

      expect(controller.animationFor('Strength'), isNull);
    });

    test('detects focus addition', () {
      final focus = CharacterFocusAssignment.manual('strength_might');

      final previous = [
        const CharacterAttribute(name: 'Strength', baseValue: 3),
      ];

      final updated = [
        CharacterAttribute(name: 'Strength', baseValue: 3, focuses: [focus]),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.addedFocusKeys, {'focus:strength_might'});
      expect(animation.hasFocusRemoval, isFalse);
    });

    test('detects focus removal', () {
      final focus = CharacterFocusAssignment.manual('strength_might');

      final previous = [
        CharacterAttribute(name: 'Strength', baseValue: 3, focuses: [focus]),
      ];

      final updated = [
        const CharacterAttribute(name: 'Strength', baseValue: 3),
      ];

      controller.update(previous, updated);

      final animation = controller.animationFor('Strength');

      expect(animation, isNotNull);
      expect(animation!.hasFocusRemoval, isTrue);
      expect(animation.removedFocuses, [focus]);
    });

    test('does not notify when attributes have not changed', () {
      var notificationCount = 0;
      controller.addListener(() {
        notificationCount++;
      });

      const attributes = [
        CharacterAttribute(
          name: 'Strength',
          baseValue: 3,
          bonuses: {'background': 1},
        ),
      ];

      controller.update(attributes, attributes);

      expect(notificationCount, 0);
    });

    test('notifies listeners when an animation is created', () {
      var notificationCount = 0;
      controller.addListener(() {
        notificationCount++;
      });

      controller.update(
        [const CharacterAttribute(name: 'Strength')],
        [const CharacterAttribute(name: 'Strength', baseValue: 3)],
      );

      expect(notificationCount, 1);
    });

    test('does not create a new animation or notify on repeated update', () {
      var notificationCount = 0;
      controller.addListener(() {
        notificationCount++;
      });

      const previous = [CharacterAttribute(name: 'Strength')];
      const updated = [CharacterAttribute(name: 'Strength', baseValue: 3)];

      controller.update(previous, updated);

      final firstAnimation = controller.animationFor('Strength');
      final firstId = firstAnimation!.id;

      expect(notificationCount, 1);

      controller.update(updated, updated);

      final repeatedAnimation = controller.animationFor('Strength');

      expect(repeatedAnimation, same(firstAnimation));
      expect(repeatedAnimation!.id, firstId);
      expect(notificationCount, 1);
    });

    test('assigns a new animation ID to each update with changes', () {
      controller.update(
        [const CharacterAttribute(name: 'Strength')],
        [const CharacterAttribute(name: 'Strength', baseValue: 3)],
      );

      final firstId = controller.animationFor('Strength')!.id;

      controller.update(
        [
          const CharacterAttribute(
            name: 'Strength',
            baseValue: 3,
            bonuses: {'background': 1},
          ),
        ],
        [
          const CharacterAttribute(
            name: 'Strength',
            baseValue: 3,
            bonuses: {'background': 2},
          ),
        ],
      );

      final secondId = controller.animationFor('Strength')!.id;

      expect(secondId, greaterThan(firstId));
    });

    test('reset clears animations and increments resetVersion', () {
      controller.update(
        [const CharacterAttribute(name: 'Strength')],
        [const CharacterAttribute(name: 'Strength', baseValue: 3)],
      );

      final previousVersion = controller.resetVersion;

      controller.reset();

      expect(controller.animationFor('Strength'), isNull);
      expect(controller.resetVersion, previousVersion + 1);
    });

    test('reset notifies listeners', () {
      var notificationCount = 0;
      controller.addListener(() {
        notificationCount++;
      });

      controller.reset();

      expect(notificationCount, 1);
    });
  });
}
