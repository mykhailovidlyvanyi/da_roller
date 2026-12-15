//test/screens/dm_screen_test.dart

import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/screens/dm_screen.dart';
import 'package:da_roller/services/npc_file_service.dart';
import 'package:da_roller/services/npc_json_codec.dart';

import '../helpers/npcs.dart';
import '../services/fake_character_file_storage.dart';

void main() {
  late NpcRosterController roster;
  late FakeCharacterFileStorage storage;

  setUp(() {
    roster = NpcRosterController();
    storage = FakeCharacterFileStorage();
  });
  tearDown(() => roster.dispose());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: DmScreen(
          roster: roster,
          fileService: NpcFileService(storage: storage),
        ),
      ),
    );
  }

  group('DmScreen', () {
    testWidgets('adds an NPC from the empty screen and names its tab', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Add NPC'));
      await tester.pump();

      expect(find.widgetWithText(InputChip, 'Unnamed'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('npc-name')), 'Warden');
      await tester.pump();

      expect(roster.selected!.name, 'Warden');
      expect(find.widgetWithText(InputChip, 'Warden'), findsOneWidget);
    });

    testWidgets('Save shows the hero sheet and Edit brings the form back', (
      tester,
    ) async {
      roster.add();
      await pumpScreen(tester);

      await tester.enterText(find.byKey(const ValueKey('npc-name')), 'Warden');
      await tester.tap(find.byKey(const ValueKey('npc-save')));
      await tester.pumpAndSettle();

      expect(roster.selected!.isSaved, isTrue);
      expect(find.byKey(const ValueKey('npc-name')), findsNothing);
      expect(find.text('NPC SHEET'), findsOneWidget);
      expect(find.byTooltip('Roll attack'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('npc-edit')));
      await tester.pumpAndSettle();

      expect(roster.selected!.isSaved, isFalse);
      expect(find.widgetWithText(TextFormField, 'Warden'), findsOneWidget);
    });

    testWidgets('the sheet shows the powers of the stat block', (tester) async {
      roster.addAll([sampleNpc()]);
      await pumpScreen(tester);

      expect(find.text('Old keeper of the gate.'), findsOneWidget);
      expect(
        find.textContaining('Once per encounter.', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('switching tabs shows the sheet or form of the chosen NPC', (
      tester,
    ) async {
      roster.addAll([sampleNpc(), Npc().withName('Bandit')]);
      await pumpScreen(tester);

      expect(find.byKey(const ValueKey('npc-edit')), findsOneWidget);

      await tester.tap(find.widgetWithText(InputChip, 'Bandit'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('npc-edit')), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Bandit'), findsOneWidget);
    });

    testWidgets('talents are added rank by rank from their chips', (
      tester,
    ) async {
      roster.add();
      await pumpScreen(tester);

      TalentLevel? level() =>
          roster.selected!.character.talents.singleOrNull?.level;

      await tester.ensureVisible(find.byKey(const ValueKey('npc-add-talent')));
      await tester.tap(find.byKey(const ValueKey('npc-add-talent')));
      await tester.pumpAndSettle();

      // Every rank is offered as soon as the one before it is chosen.
      for (final (label, rank) in [
        ('Scouting: Novice', TalentLevel.novice),
        ('Scouting: Expert', TalentLevel.expert),
        ('Scouting: Master', TalentLevel.master),
      ]) {
        final chip = find.widgetWithText(ActionChip, label);

        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pump();

        expect(level(), rank);
      }

      expect(
        find.byKey(const ValueKey('npc-talent-option-scouting')),
        findsNothing,
      );

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(InputChip, 'Scouting: Master'), findsOne);

      await tester.tap(find.byTooltip('Remove talent'));
      await tester.pump();

      expect(level(), isNull);
    });

    testWidgets('typed values go into the NPC', (tester) async {
      roster.add();
      await pumpScreen(tester);

      await tester.enterText(
        find.byKey(const ValueKey('npc-attribute-willpower')),
        '7',
      );
      await tester.enterText(find.byKey(const ValueKey('npc-health')), '60');
      await tester.enterText(find.byKey(const ValueKey('npc-speed')), '14');
      await tester.pump();

      expect(roster.selected!.attribute('willpower'), 7);
      expect(roster.selected!.character.combat.maxHealth, 60);
      expect(roster.selected!.speedOverride, 14);

      await tester.enterText(find.byKey(const ValueKey('npc-speed')), '');
      await tester.pump();

      expect(roster.selected!.speedOverride, isNull);
    });

    testWidgets('adds a focus from the menu of its attribute', (tester) async {
      roster.add();
      await pumpScreen(tester);

      await tester.tap(find.byTooltip('Add focus').at(7));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Morale').last);
      await tester.pumpAndSettle();

      expect(roster.selected!.focuses, ['willpower_morale']);
      expect(find.widgetWithText(InputChip, 'Morale'), findsOneWidget);
    });

    testWidgets('adds a custom spell with its name', (tester) async {
      roster.add();
      await pumpScreen(tester);

      await tester.ensureVisible(find.text('Add custom spell'));
      await tester.tap(find.text('Add custom spell'));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Spell'),
        'Ember Lash',
      );
      await tester.pump();

      final spell = roster.selected!.customSpells.single;
      expect(spell.customName, 'Ember Lash');
      expect(spell.isCustom, isTrue);
    });

    testWidgets('adds a custom stunt, favoured from the start', (tester) async {
      roster.add();
      await pumpScreen(tester);

      await tester.ensureVisible(find.text('Add custom stunt'));
      await tester.tap(find.text('Add custom stunt'));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stunt'),
        'Fade Burst',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Cost (SP)'),
        '3',
      );
      await tester.pump();

      final stunt = roster.selected!.customStunts.single;
      expect(stunt.name, 'Fade Burst');
      expect(stunt.cost, 3);
      expect(roster.selected!.favoriteStuntIds, [stunt.id]);

      await tester.ensureVisible(find.byTooltip('Remove stunt'));
      await tester.tap(find.byTooltip('Remove stunt'));
      await tester.pump();

      expect(roster.selected!.customStunts, isEmpty);
      expect(roster.selected!.favoriteStuntIds, isEmpty);
    });

    testWidgets('deletes the NPC after confirming', (tester) async {
      roster
        ..add()
        ..update(roster.selected!.withName('Warden'));
      await pumpScreen(tester);

      await tester.tap(find.widgetWithIcon(IconButton, Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(roster.npcs, isEmpty);
      expect(find.widgetWithText(FilledButton, 'Add NPC'), findsOneWidget);
    });

    testWidgets('the x of a tab deletes its NPC and keeps the open one', (
      tester,
    ) async {
      roster.addAll([Npc().withName('Warden'), Npc().withName('Bandit')]);
      await pumpScreen(tester);

      final close = find.descendant(
        of: find.widgetWithText(InputChip, 'Bandit'),
        matching: find.byIcon(Icons.close),
      );

      await tester.tap(close);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(roster.npcs, hasLength(2));

      await tester.tap(close);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(roster.npcs.single.name, 'Warden');
      expect(roster.selected!.name, 'Warden');
    });

    testWidgets(
      'dragging a tab changes the order of the NPCs',
      (tester) async {
        roster.addAll([
          for (final name in ['Warden', 'Bandit', 'Smith'])
            Npc().withName(name),
        ]);
        await pumpScreen(tester);

        Finder tab(String name) => find.widgetWithText(InputChip, name);
        final isTouch =
            debugDefaultTargetPlatformOverride == TargetPlatform.android;

        final start = tester.getCenter(tab('Warden'));
        final end = tester.getTopRight(tab('Smith'));

        final gesture = await tester.startGesture(
          start,
          kind: isTouch ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
        );
        // A phone needs a long press first.
        if (isTouch) await tester.pump(const Duration(seconds: 1));
        for (var i = 0; i < 10; i++) {
          await gesture.moveBy(Offset((end.dx - start.dx) / 10, 0));
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pumpAndSettle();

        expect(roster.npcs.map((n) => n.name), ['Bandit', 'Smith', 'Warden']);
        expect(roster.selected!.name, 'Warden');
        expect(
          tester.getCenter(tab('Warden')).dx,
          greaterThan(tester.getCenter(tab('Smith')).dx),
        );

        // A plain click still opens a tab.
        await tester.tap(tab('Bandit'));
        await tester.pumpAndSettle();
        expect(roster.selected!.name, 'Bandit');
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.android,
      }),
    );

    testWidgets('exports all NPCs into one file', (tester) async {
      roster
        ..add()
        ..update(roster.selected!.withName('Warden'))
        ..add()
        ..update(roster.selected!.withName('Bandit'));
      await pumpScreen(tester);

      await tester.tap(find.byTooltip('Export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export all NPCs'));
      await tester.pumpAndSettle();

      final saved = const NpcJsonCodec().decodeBytes(
        storage.savedFiles['npcs.json']!,
      );
      expect(saved.map((n) => n.name), ['Warden', 'Bandit']);
      expect(find.text('NPCs saved to a file'), findsOneWidget);
    });

    testWidgets('exports only the open NPC', (tester) async {
      roster
        ..add()
        ..update(roster.selected!.withName('Warden'))
        ..add()
        ..update(roster.selected!.withName('Bandit'));
      await pumpScreen(tester);

      await tester.tap(find.byTooltip('Export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export this NPC'));
      await tester.pumpAndSettle();

      expect(storage.savedFiles.keys, ['Bandit.json']);
    });

    testWidgets('imports the NPCs of a file as new tabs', (tester) async {
      storage.pickedBytes = const NpcJsonCodec().encodeBytes([
        sampleNpc(),
        Npc().withName('Bandit'),
      ]);
      await pumpScreen(tester);

      await tester.tap(find.widgetWithText(TextButton, 'Import NPCs'));
      await tester.pumpAndSettle();

      expect(roster.npcs.map((n) => n.name), ['Warden', 'Bandit']);
      expect(roster.selected!.name, 'Warden');
      expect(find.byKey(const ValueKey('npc-edit')), findsOneWidget);
    });

    testWidgets('tells when the file is not an NPC file', (tester) async {
      storage.pickedBytes = Uint8List.fromList('{}'.codeUnits);
      await pumpScreen(tester);

      await tester.tap(find.byTooltip('Import NPCs'));
      await tester.pumpAndSettle();

      expect(roster.npcs, isEmpty);
      expect(
        find.text('This is not an NPC file or it is damaged'),
        findsOneWidget,
      );
    });
  });
}
