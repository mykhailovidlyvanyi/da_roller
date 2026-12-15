//test/services/npc_file_service_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/data/weapon_groups.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/models/talents/talent_level.dart';
import 'package:da_roller/services/npc_file_service.dart';
import 'package:da_roller/services/npc_json_codec.dart';

import '../helpers/npcs.dart';
import 'fake_character_file_storage.dart';

Uint8List _bytes(Object json) =>
    Uint8List.fromList(utf8.encode(jsonEncode(json)));

void main() {
  const codec = NpcJsonCodec();

  group('NpcJsonCodec', () {
    test('reads back the NPC and its hero sheet', () {
      final sample = sampleNpc();
      final npc = codec.decode(codec.encode([sample])).single;

      expect(npc.name, 'Warden');
      expect(npc.description, 'Old keeper of the gate.');
      expect(npc.attribute('willpower'), 7);
      expect(npc.focusesOf('strength'), ['strength_heavy_blades']);
      expect(npc.weaponGroups, [WeaponGroup.brawling, WeaponGroup.heavyBlades]);
      expect(npc.character.talents.single.level, TalentLevel.master);
      expect(npc.character.combat.maxHealth, 60);
      expect(npc.character.combat.maxMana, 20);
      expect(npc.favoredStunts, 'Lightning Attack, Skirmish.');
      expect(npc.powers.single.name, 'Stone Skin');
      expect(npc.speedOverride, 14);
      expect(npc.defenseOverride, isNull);
      expect(npc.sharesRolls, isTrue);
      expect(npc.isSaved, isTrue);

      final inventory = npc.character.inventory;
      expect(inventory.meleeWeapons.single.catalogId, 'longsword');
      expect(inventory.armors.single.catalogId, 'light_plate_armour');
      expect(
        npc.character.equipment.equippedMeleeWeaponId,
        inventory.meleeWeapons.single.id,
      );
    });

    test('keeps a custom spell with its own texts and roll', () {
      final spell = codec
          .decode(codec.encode([sampleNpc()]))
          .single
          .customSpells
          .single;

      expect(spell.customName, 'Ember Lash');
      expect(spell.customDescription, 'A whip of fire.');
      expect(spell.isCustom, isTrue);
      expect(spell.id, startsWith('custom_'));
      expect(spell.school, SpellSchool.spirit);
      expect(spell.roll!.diceCount, 1);
      expect(spell.roll!.isPenetrating, isTrue);
    });

    test('keeps an NPC still in the form and one with hidden rolls', () {
      final npc = codec
          .decode(codec.encode([Npc(isSaved: false, sharesRolls: false)]))
          .single;

      expect(npc.isSaved, isFalse);
      expect(npc.sharesRolls, isFalse);
    });

    test('gives every NPC read from a file a new id', () {
      final sample = sampleNpc();
      final read = codec.decode(codec.encode([sample])).single;

      expect(read.id, isNot(sample.id));
      expect(read.character.id, isNot(sample.character.id));
    });

    test('keeps the order of several NPCs', () {
      final npcs = codec.decode(
        codec.encode([Npc().withName('A'), Npc().withName('B')]),
      );

      expect(npcs.map((n) => n.name), ['A', 'B']);
    });

    test('rejects a file of another kind', () {
      expect(
        () => codec.decodeBytes(_bytes({'format': 'da_roller.character'})),
        throwsFormatException,
      );
      expect(
        () => codec.decodeBytes(Uint8List.fromList([0xff, 0xfe])),
        throwsFormatException,
      );
    });

    test('rejects a newer version, no NPCs and a damaged sheet', () {
      expect(
        () => codec.decodeBytes(
          _bytes({'format': NpcJsonCodec.format, 'version': 2, 'npcs': []}),
        ),
        throwsFormatException,
      );
      expect(
        () => codec.decodeBytes(
          _bytes({'format': NpcJsonCodec.format, 'version': 1, 'npcs': []}),
        ),
        throwsFormatException,
      );
      expect(
        () => codec.decodeBytes(
          _bytes({
            'format': NpcJsonCodec.format,
            'version': 1,
            'npcs': [
              {'character': 'not a sheet'},
            ],
          }),
        ),
        throwsFormatException,
      );
    });
  });

  group('NpcFileService', () {
    late FakeCharacterFileStorage storage;
    late NpcFileService service;

    setUp(() {
      storage = FakeCharacterFileStorage();
      service = NpcFileService(storage: storage);
    });

    test('names a file of one NPC after it and of several "npcs"', () {
      expect(NpcFileService.fileNameFor([Npc().withName('A/B')]), 'A_B.json');
      expect(NpcFileService.fileNameFor([Npc()]), 'npcs.json');
      expect(
        NpcFileService.fileNameFor([Npc().withName('A'), Npc().withName('B')]),
        'npcs.json',
      );
    });

    test('exports NPCs and imports them back', () async {
      expect(await service.export([sampleNpc()]), isTrue);

      storage.pickedBytes = storage.savedFiles['Warden.json'];
      final imported = await service.import();

      expect(imported!.single.name, 'Warden');
    });

    test('reports a cancelled dialog', () async {
      storage.savesFiles = false;

      expect(await service.export([sampleNpc()]), isFalse);
      expect(await service.import(), isNull);
    });
  });
}
