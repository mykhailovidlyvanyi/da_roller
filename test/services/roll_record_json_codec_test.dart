//test/services/roll_record_json_codec_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/services/roll_record_json_codec.dart';

RollRecord _record({
  DiceRollSubject? subject,
  int? targetNumber,
  bool hidesTargetNumber = false,
  DiceReroll? reroll,
  RollTarget? target,
}) {
  return RollRecord(
    characterId: 'aria-id',
    characterName: 'Aria',
    origin: RollOrigin.local,
    subject: subject,
    target: target,
    diceResults: const [4, 5, 2],
    totalModifier: 3,
    targetNumber: targetNumber,
    hidesTargetNumber: hidesTargetNumber,
    reroll: reroll,
  );
}

// Sends the record the way PubNub carries it: as JSON text.
RollRecord? _sendAndRead(RollRecord record) {
  const codec = RollRecordJsonCodec();
  final text = jsonEncode(codec.encode(record));

  return codec.decode(jsonDecode(text));
}

void main() {
  group('RollRecordJsonCodec', () {
    test('reads back a roll as a roll of another player', () {
      final read = _sendAndRead(_record(targetNumber: 13))!;

      expect(read.origin, RollOrigin.remote);
      expect(read.characterId, 'aria-id');
      expect(read.characterName, 'Aria');
      expect(read.subject, isNull);
      expect(read.diceResults, [4, 5, 2]);
      expect(read.totalModifier, 3);
      expect(read.targetNumber, 13);
      expect(read.total, 14);
      expect(read.isSuccess, isTrue);
    });

    test('sends a roll without details as its total and number of dice', () {
      final hidden = _record(targetNumber: 13).withoutDetails();
      final json = const RollRecordJsonCodec().encode(hidden);

      expect(json.keys, isNot(contains('dice')));
      expect(json.keys, isNot(contains('totalModifier')));

      final read = _sendAndRead(hidden)!;
      expect(read.diceResults, isEmpty);
      expect(read.diceCount, 3);
      expect(read.total, 14);
      expect(read.isSuccess, isTrue);
    });

    test('keeps that a roll is a reroll, with its talent if known', () {
      final known = _record(
        subject: const InitiativeRollSubject(),
        reroll: (talentId: 'quick_reflexes'),
      );

      expect(_sendAndRead(known)!.subject, isA<InitiativeRollSubject>());
      expect(_sendAndRead(known)!.reroll?.talentId, 'quick_reflexes');
      expect(_sendAndRead(_record(reroll: (talentId: null)))!.reroll, (
        talentId: null,
      ));
      expect(_sendAndRead(_record())!.reroll, isNull);
    });

    test('keeps who a roll was made against', () {
      const target = RollTarget(name: 'Genlock 2', tokenId: 'genlock-2');

      expect(_sendAndRead(_record(target: target))!.target, target);
      const hero = RollTarget(name: 'Bran', tokenId: 't1', characterId: 'b1');
      expect(_sendAndRead(_record(target: hero))!.target, hero);
      expect(_sendAndRead(_record())!.target, isNull);
    });

    test('keeps that the target number is hidden from the players', () {
      final hidden = _record(targetNumber: 14, hidesTargetNumber: true);

      expect(_sendAndRead(hidden)!.hidesTargetNumber, isTrue);
      expect(_sendAndRead(_record(targetNumber: 14))!.hidesTargetNumber, false);
    });

    test('keeps a roll whose target it cannot read, without it', () {
      final json = const RollRecordJsonCodec().encode(_record())
        ..['target'] = {'name': 'Genlock'};

      final read = const RollRecordJsonCodec().decode(json)!;

      expect(read.target, isNull);
      expect(read.diceResults, [4, 5, 2]);
    });

    test('keeps the name of a custom spell', () {
      final cast =
          _sendAndRead(
                _record(
                  subject: const SpellcastingRollSubject(
                    'custom_1',
                    spellName: 'Ember Lash',
                  ),
                ),
              )!.subject
              as SpellcastingRollSubject;
      expect(cast.spellName, 'Ember Lash');

      final effect =
          _sendAndRead(
                _record(
                  subject: const SpellEffectRollSubject(
                    spellId: 'custom_1',
                    isHealing: false,
                    spellName: 'Ember Lash',
                  ),
                ),
              )!.subject
              as SpellEffectRollSubject;
      expect(effect.spellName, 'Ember Lash');
    });

    test('keeps the ids of every kind of subject', () {
      final attribute =
          _sendAndRead(
                _record(subject: const AttributeRollSubject('STRENGTH')),
              )!.subject
              as AttributeRollSubject;
      expect(attribute.attributeName, 'STRENGTH');

      final focus =
          _sendAndRead(
                _record(
                  subject: const FocusRollSubject(
                    attributeName: 'DEXTERITY',
                    focusId: 'stealth',
                  ),
                ),
              )!.subject
              as FocusRollSubject;
      expect(focus.attributeName, 'DEXTERITY');
      expect(focus.focusId, 'stealth');

      final attack =
          _sendAndRead(
                _record(
                  subject: const AttackRollSubject(
                    weaponCatalogId: 'longsword',
                    weaponName: 'Longsword',
                  ),
                ),
              )!.subject
              as AttackRollSubject;
      expect(attack.weaponCatalogId, 'longsword');
      expect(attack.weaponName, 'Longsword');

      final damage =
          _sendAndRead(
                _record(
                  subject: const DamageRollSubject(weaponName: 'Grandpa axe'),
                ),
              )!.subject
              as DamageRollSubject;
      expect(damage.weaponCatalogId, isNull);
      expect(damage.weaponName, 'Grandpa axe');

      final spellcasting =
          _sendAndRead(
                _record(subject: const SpellcastingRollSubject('arcane_lance')),
              )!.subject
              as SpellcastingRollSubject;
      expect(spellcasting.spellId, 'arcane_lance');

      final effect =
          _sendAndRead(
                _record(
                  subject: const SpellEffectRollSubject(
                    spellId: 'heal',
                    isHealing: true,
                  ),
                ),
              )!.subject
              as SpellEffectRollSubject;
      expect(effect.spellId, 'heal');
      expect(effect.isHealing, isTrue);

      expect(
        _sendAndRead(_record(subject: const RestManaRollSubject()))!.subject,
        isA<RestManaRollSubject>(),
      );
      for (final kind in MagicMishapRollKind.values) {
        final mishap =
            _sendAndRead(
                  _record(
                    subject: MagicMishapRollSubject(
                      spellId: 'grease',
                      kind: kind,
                    ),
                  ),
                )!.subject
                as MagicMishapRollSubject;
        expect(mishap.spellId, 'grease');
        expect(mishap.kind, kind);
      }
    });

    test('keeps a roll whose subject this app does not know', () {
      final json = const RollRecordJsonCodec().encode(_record())
        ..['subject'] = {'kind': 'somethingNew'};

      final read = const RollRecordJsonCodec().decode(json)!;

      expect(read.subject, isNull);
      expect(read.diceResults, [4, 5, 2]);
    });

    test('drops what is not a roll it can read', () {
      const codec = RollRecordJsonCodec();
      Map<String, dynamic> valid() => codec.encode(_record());

      expect(codec.decode('text'), isNull);
      expect(codec.decode(valid()..['v'] = 2), isNull);
      expect(codec.decode(valid()..remove('characterName')), isNull);
      expect(codec.decode(valid()..['dice'] = [4, 7, 2]), isNull);
      expect(codec.decode(valid()..['dice'] = []), isNull);
      expect(codec.decode(valid()..['dice'] = ['4']), isNull);
      expect(
        codec.decode(
          codec.encode(_record().withoutDetails())..['diceCount'] = 0,
        ),
        isNull,
      );
      expect(codec.decode(valid()..['targetNumber'] = '13'), isNull);
    });
  });
}
