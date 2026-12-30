//lib/services/roll_record_json_codec.dart

import 'package:collection/collection.dart';

import 'package:da_roller/models/dice/dice_roll.dart';
import 'package:da_roller/models/dice/dice_roll_subject.dart';
import 'package:da_roller/models/dice/roll_record.dart';
import 'package:da_roller/models/dice/roll_target.dart';

/// Turns a roll of the roll history into JSON that other players at the
/// table read, and back.
///
/// The subject keeps its ids, so each player sees the roll in the language
/// of their own app.
class RollRecordJsonCodec {
  // Raise it when the layout changes in a way older versions of the app
  // cannot read.
  static const int version = 1;

  const RollRecordJsonCodec();

  Map<String, dynamic> encode(RollRecord record) {
    return {
      'v': version,
      'id': ?record.id,
      'characterId': record.characterId,
      'characterName': record.characterName,
      'subject': ?_subjectOrNull(record.subject),
      if (record.target case final target?)
        'target': {
          'name': target.name,
          'tokenId': target.tokenId,
          'characterId': ?target.characterId,
        },
      if (record.sumOnly case final sum?) ...{
        'total': sum.total,
        'diceCount': sum.diceCount,
      } else ...{
        'dice': record.diceResults,
        'totalModifier': record.totalModifier,
      },
      'targetNumber': ?record.targetNumber,
      if (record.hidesTargetNumber) 'hidesTargetNumber': true,
      if (record.reroll case final reroll?)
        'reroll': {'talentId': ?reroll.talentId},
      'askedAttackId': ?record.askedAttackId,
      'turnId': ?record.turnId,
    };
  }

  /// Reads a roll another player sent. Returns null for anything that is not
  /// a roll of a version this app can read, so a broken message never
  /// reaches the history. A subject this app does not know is left out and
  /// the roll is kept, and so is one with a broken target, without it.
  RollRecord? decode(Object? json, {RollOrigin origin = RollOrigin.remote}) {
    if (json is! Map) return null;

    final version = json['v'];
    final characterId = json['characterId'];
    final characterName = json['characterName'];
    final sumOnly = switch ((json['total'], json['diceCount'])) {
      (final int total, final int diceCount) => (
        total: total,
        diceCount: diceCount,
      ),
      _ => null,
    };
    final dice = sumOnly == null ? json['dice'] : const <int>[];
    final totalModifier = sumOnly == null ? json['totalModifier'] : 0;
    final targetNumber = json['targetNumber'];

    if (version is! int || version > RollRecordJsonCodec.version) return null;
    if (characterId is! String || characterName is! String) return null;
    if (dice is! List || dice.any((value) => value is! int)) return null;
    if (totalModifier is! int) return null;
    if (targetNumber != null && targetNumber is! int) return null;

    try {
      return RollRecord(
        id: switch (json['id']) {
          final String id => id,
          _ => null,
        },
        characterId: characterId,
        characterName: characterName,
        origin: origin,
        subject: _readSubject(json['subject']),
        target: _readTarget(json['target']),
        diceResults: dice.cast<int>(),
        totalModifier: totalModifier,
        hidesDetails: sumOnly != null,
        sumOnly: sumOnly,
        targetNumber: targetNumber as int?,
        hidesTargetNumber: json['hidesTargetNumber'] == true,
        reroll: _readReroll(json['reroll']),
        askedAttackId: switch (json['askedAttackId']) {
          final String id => id,
          _ => null,
        },
        turnId: switch (json['turnId']) {
          final String id => id,
          _ => null,
        },
      );
    } on ArgumentError {
      return null;
    }
  }

  RollTarget? _readTarget(Object? json) {
    if (json is! Map) return null;

    final name = json['name'];
    final tokenId = json['tokenId'];
    if (name is! String || tokenId is! String) return null;

    final characterId = json['characterId'];
    return RollTarget(
      name: name,
      tokenId: tokenId,
      characterId: characterId is String ? characterId : null,
    );
  }

  DiceReroll? _readReroll(Object? json) {
    if (json is! Map) return null;

    final talentId = json['talentId'];
    return (talentId: talentId is String ? talentId : null);
  }

  Map<String, dynamic>? _subjectOrNull(DiceRollSubject? subject) {
    return switch (subject) {
      AttributeRollSubject(:final attributeName) => {
        'kind': 'attribute',
        'attributeName': attributeName,
      },
      FocusRollSubject(:final attributeName, :final focusId) => {
        'kind': 'focus',
        'attributeName': attributeName,
        'focusId': focusId,
      },
      AttackRollSubject(:final weaponCatalogId, :final weaponName) => {
        'kind': 'attack',
        'weaponCatalogId': ?weaponCatalogId,
        'weaponName': weaponName,
      },
      DamageRollSubject(:final weaponCatalogId, :final weaponName) => {
        'kind': 'damage',
        'weaponCatalogId': ?weaponCatalogId,
        'weaponName': weaponName,
      },
      SpellcastingRollSubject(:final spellId, :final spellName) => {
        'kind': 'spellcasting',
        'spellId': spellId,
        'spellName': ?spellName,
      },
      SpellEffectRollSubject(
        :final spellId,
        :final isHealing,
        :final isMana,
        :final spellName,
      ) =>
        {
          'kind': 'spellEffect',
          'spellId': spellId,
          'isHealing': isHealing,
          if (isMana) 'isMana': true,
          'spellName': ?spellName,
        },
      InitiativeRollSubject() => {'kind': 'initiative'},
      RestManaRollSubject() => {'kind': 'restMana'},
      MagicMishapRollSubject(:final spellId, :final kind) => {
        'kind': 'magicMishap',
        'spellId': spellId,
        'roll': kind.name,
      },
      null => null,
    };
  }

  DiceRollSubject? _readSubject(Object? json) {
    if (json is! Map) return null;

    String? text(String key) {
      final value = json[key];
      return value is String ? value : null;
    }

    final attributeName = text('attributeName');
    final focusId = text('focusId');
    final weaponName = text('weaponName');
    final spellId = text('spellId');
    final isHealing = json['isHealing'];
    final mishapRoll = MagicMishapRollKind.values.firstWhereOrNull(
      (kind) => kind.name == json['roll'],
    );

    return switch (json['kind']) {
      'attribute' when attributeName != null => AttributeRollSubject(
        attributeName,
      ),
      'focus' when attributeName != null && focusId != null => FocusRollSubject(
        attributeName: attributeName,
        focusId: focusId,
      ),
      'attack' when weaponName != null => AttackRollSubject(
        weaponCatalogId: text('weaponCatalogId'),
        weaponName: weaponName,
      ),
      'damage' when weaponName != null => DamageRollSubject(
        weaponCatalogId: text('weaponCatalogId'),
        weaponName: weaponName,
      ),
      'spellcasting' when spellId != null => SpellcastingRollSubject(
        spellId,
        spellName: text('spellName'),
      ),
      'spellEffect' when spellId != null && isHealing is bool =>
        SpellEffectRollSubject(
          spellId: spellId,
          isHealing: isHealing,
          isMana: json['isMana'] == true,
          spellName: text('spellName'),
        ),
      'initiative' => const InitiativeRollSubject(),
      'restMana' => const RestManaRollSubject(),
      'magicMishap' when spellId != null && mishapRoll != null =>
        MagicMishapRollSubject(spellId: spellId, kind: mishapRoll),
      _ => null,
    };
  }
}
