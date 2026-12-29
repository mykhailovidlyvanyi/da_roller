//test/widgets/dice/history/roll_history_panel_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/widgets/dice/history/roll_history_panel.dart';

RollRecord _record(
  DiceRollSubject? subject, {
  String name = 'Aria',
  List<int> dice = const [3, 5, 6],
  int modifier = 0,
  int? targetNumber,
  bool hidesTargetNumber = false,
  RollOrigin origin = RollOrigin.local,
  bool hidesDetails = false,
  RollTarget? target,
}) {
  return RollRecord(
    characterId: name,
    characterName: name,
    origin: origin,
    subject: subject,
    target: target,
    diceResults: dice,
    totalModifier: modifier,
    targetNumber: targetNumber,
    hidesTargetNumber: hidesTargetNumber,
    hidesDetails: hidesDetails,
  );
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final uk = lookupAppLocalizations(const Locale('uk'));

  String label(DiceRollSubject? subject, {AppLocalizations? l10n}) {
    final localizations = l10n ?? en;

    return rollSubjectLabel(
      _record(subject),
      localizations,
      localizations.localeName,
    );
  }

  group('rollSubjectLabel', () {
    test('marks the rolls of a magic mishap', () {
      expect(
        label(
          const MagicMishapRollSubject(
            spellId: 'grease',
            kind: MagicMishapRollKind.selfDiscipline,
          ),
        ),
        'Magic mishap (Grease): Self-Discipline (Willpower)',
      );
      expect(
        label(
          const MagicMishapRollSubject(
            spellId: 'grease',
            kind: MagicMishapRollKind.tormentFaith,
          ),
          l10n: uk,
        ),
        'Магічний нещасний випадок (Мастило): Віра (Сила волі)',
      );
      expect(
        label(
          const MagicMishapRollSubject(
            spellId: 'grease',
            kind: MagicMishapRollKind.tranceMinutes,
          ),
        ),
        'Magic mishap (Grease): Trance minutes',
      );
    });

    test('names an attribute test by the attribute', () {
      expect(label(const AttributeRollSubject('STRENGTH')), 'Strength');
      expect(label(const AttributeRollSubject('STRENGTH'), l10n: uk), 'Сила');
    });

    test('names a focus test by the focus and its attribute', () {
      const subject = FocusRollSubject(
        attributeName: 'STRENGTH',
        focusId: 'strength_axes',
      );

      expect(label(subject), 'Axes (Strength)');
      expect(label(subject, l10n: uk), 'Сокири (Сила)');
    });

    test('names attack and damage rolls by the weapon', () {
      expect(
        label(const AttackRollSubject(weaponName: 'Old Axe')),
        'Attack (Old Axe)',
      );
      expect(
        label(const DamageRollSubject(weaponName: 'Old Axe'), l10n: uk),
        'Шкода (Old Axe)',
      );
    });

    test('names spell rolls by the spell', () {
      expect(label(const SpellcastingRollSubject('heal')), 'Cast (Heal)');
      expect(
        label(const SpellcastingRollSubject('shelter'), l10n: uk),
        'Заклинання (Укриття)',
      );
      expect(
        label(const SpellEffectRollSubject(spellId: 'heal', isHealing: true)),
        'Healing (Heal)',
      );
      expect(
        label(
          const SpellEffectRollSubject(spellId: 'shelter', isHealing: false),
          l10n: uk,
        ),
        'Шкода (Укриття)',
      );
    });

    test('names rest for Mana and rolls of the dice panel', () {
      expect(label(const RestManaRollSubject()), 'Rest for Mana');
      expect(label(null), 'Roll 3d6');
      expect(label(null, l10n: uk), 'Кидок 3d6');
    });
  });

  group('RollHistoryPanel', () {
    Widget wrap(Widget child) {
      return MaterialApp(home: Scaffold(body: child));
    }

    testWidgets('shows each roll with its dice, modifiers and total', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(
                const FocusRollSubject(
                  attributeName: 'STRENGTH',
                  focusId: 'strength_axes',
                ),
                modifier: 3,
              ),
            ],
          ),
        ),
      );

      expect(
        find.text('Aria - Axes (Strength) - 3, 5, 6, +3 = 17'),
        findsOneWidget,
      );
    });

    testWidgets('shows who a roll was made against after what it was for', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(
                const AttackRollSubject(weaponName: 'Longsword'),
                modifier: 4,
                target: const RollTarget(name: 'Genlock 2', tokenId: 'g2'),
              ),
            ],
          ),
        ),
      );

      expect(
        find.text(
          'Aria - Attack (Longsword) → Genlock 2 - 3, 5, 6, +4 = 18',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows the oldest roll on top and the latest below', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(null, dice: [1, 1, 1]),
              _record(null, dice: [6, 6, 6], modifier: -2),
            ],
          ),
        ),
      );

      final older = find.text('Aria - Roll 3d6 - 1, 1, 1, +0 = 3');
      final latest = find.text('Aria - Roll 3d6 - 6, 6, 6, -2 = 16');

      expect(
        tester.getTopLeft(older).dy,
        lessThan(tester.getTopLeft(latest).dy),
      );
    });

    testWidgets('ends a roll with a target number with its outcome', (
      tester,
    ) async {
      const casting = SpellcastingRollSubject('heal');

      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(casting, modifier: 2, targetNumber: 16),
              _record(casting, modifier: 1, targetNumber: 16),
            ],
          ),
        ),
      );

      expect(
        find.text('Aria - Cast (Heal) - 3, 5, 6, +2 = 16 - Success (TN 16)'),
        findsOneWidget,
      );
      expect(
        find.text('Aria - Cast (Heal) - 3, 5, 6, +1 = 15 - Failure (TN 16)'),
        findsOneWidget,
      );
    });

    testWidgets('reads a note of lost Health as its sum', (tester) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: const [
              HealthNote(
                name: 'Bran',
                before: 25,
                damage: 8,
                armor: 3,
                after: 20,
              ),
            ],
          ),
        ),
      );

      expect(
        find.text('Bran - Health: 25 - (8 - 3) = 20', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('reads a note of regained Health as its sum', (tester) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              HealthNote.healed(
                name: 'Bran',
                before: 20,
                healing: 5,
                after: 25,
                isFull: false,
              ),
              HealthNote.healed(
                name: 'Cara',
                before: 28,
                healing: 5,
                after: 30,
                isFull: true,
              ),
            ],
          ),
        ),
      );

      expect(
        find.text('Bran - Health: 20 + 5 = 25', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('Cara - Health: 28 + 5 = 30 (maximum)', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('tells that a cast for the dying changed nothing', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const RollHistoryPanel(
            entries: [
              HealthRefusedNote(
                name: 'Bran',
                reason: HealthRefusalReason.notDying,
                casterId: 'aria',
              ),
            ],
          ),
        ),
      );

      expect(
        find.text('Bran - Health: no change, not dying', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('shows the game master the number of a hidden Defence', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(
                null,
                modifier: 2,
                targetNumber: 12,
                hidesTargetNumber: true,
              ),
            ],
            isGameMaster: true,
          ),
        ),
      );

      expect(find.textContaining('= 16 - Success (TN 12)'), findsOneWidget);
    });

    testWidgets('names the Defence of a target in place of its number', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(
                null,
                modifier: 2,
                targetNumber: 12,
                hidesTargetNumber: true,
              ),
            ],
          ),
        ),
      );

      expect(find.textContaining('= 16 - Success (Defence)'), findsOneWidget);
    });

    testWidgets('colors the names of other players\' characters', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(null),
              _record(null, name: 'Bran', origin: RollOrigin.remote),
            ],
          ),
        ),
      );

      Color? nameColor(String name) {
        final text = tester.widget<Text>(find.textContaining('$name - '));
        final span = text.textSpan! as TextSpan;
        final nameSpan = span.children!.whereType<TextSpan>().firstWhere(
          (child) => child.text == name,
        );

        return nameSpan.style?.color;
      }

      expect(nameColor('Aria'), AppColors.foreground);
      expect(nameColor('Bran'), AppColors.otherPlayer);
    });

    testWidgets('marks a roll whose details only the game master sees', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [
              _record(null, name: 'GM (Warden)', hidesDetails: true),
              _record(null, name: 'GM (Bandit)'),
            ],
            isGameMaster: true,
          ),
        ),
      );

      expect(find.textContaining('details only GM sees'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'GM \(Warden\).*details only GM sees')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });

    testWidgets('shows the players only the total of a roll without details', (
      tester,
    ) async {
      final hidden = _record(
        const InitiativeRollSubject(),
        name: 'GM (Warden)',
        dice: const [6, 6, 5],
        modifier: 3,
        hidesDetails: true,
      );
      const total = 'GM (Warden) - Initiative - 20';

      // On the device of the game master, for a hero there.
      await tester.pumpWidget(wrap(RollHistoryPanel(entries: [hidden])));
      expect(find.text(total, findRichText: true), findsOneWidget);

      // On another device, even that of a second game master.
      await tester.pumpWidget(
        wrap(
          RollHistoryPanel(
            entries: [hidden.withoutDetails()],
            isGameMaster: true,
          ),
        ),
      );
      expect(find.text(total, findRichText: true), findsOneWidget);

      await tester.pumpWidget(
        wrap(RollHistoryPanel(entries: [hidden], isGameMaster: true)),
      );
      expect(find.textContaining('6, 6, 5, +3 = 20'), findsOneWidget);
    });

    testWidgets('says when there are no rolls yet', (tester) async {
      await tester.pumpWidget(wrap(RollHistoryPanel(entries: const [])));

      expect(find.text('No rolls yet'), findsOneWidget);
    });
  });
}
