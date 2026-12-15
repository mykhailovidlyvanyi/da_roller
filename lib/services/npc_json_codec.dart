//lib/services/npc_json_codec.dart

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/spells/spell.dart';
import 'package:da_roller/services/character_json_codec.dart';
import 'package:da_roller/services/favored_stunts_reader.dart';

typedef _Json = Map<String, dynamic>;

/// Turns NPCs into the text of an export file and back.
///
/// The file is JSON: a format marker, the format version and a list of
/// NPCs, so one file holds a single NPC or the whole roster. The hero sheet
/// of each NPC is kept as a character file inside it. Every read gives the
/// NPCs fresh ids, so an import never replaces an NPC that is already open.
class NpcJsonCodec {
  // Marks a file as NPCs exported from this app.
  static const String format = 'da_roller.npcs';

  // Raise it when the file layout changes in a way older versions of the
  // app cannot read, and teach decode to read the older versions.
  static const int version = 1;

  // Extension of export files, without the leading dot.
  static const String fileExtension = 'json';

  static const _characterCodec = CharacterJsonCodec();

  const NpcJsonCodec();

  String encode(List<Npc> npcs) {
    return const JsonEncoder.withIndent('  ').convert({
      'format': format,
      'version': version,
      'npcs': [for (final npc in npcs) _npc(npc)],
    });
  }

  Uint8List encodeBytes(List<Npc> npcs) =>
      Uint8List.fromList(utf8.encode(encode(npcs)));

  /// Reads NPCs from the text of an export file. Throws a
  /// [FormatException] when the text is not an NPC file of a version this
  /// app can read, holds no NPCs or a damaged one.
  List<Npc> decode(String source) {
    final Object? json;

    try {
      json = jsonDecode(source);
    } on FormatException {
      throw const FormatException('The file is not JSON.');
    }

    if (json is! _Json || json['format'] != format) {
      throw const FormatException('The file is not an NPC file.');
    }

    final fileVersion = json['version'];

    if (fileVersion is! int || fileVersion < 1 || fileVersion > version) {
      throw FormatException('Unsupported NPC file version: $fileVersion.');
    }

    final List<Npc> npcs;

    try {
      npcs = [for (final npc in json['npcs'] as List) _readNpc(npc as _Json)];
    } on FormatException {
      rethrow;
    } catch (error) {
      // Wrong types where a list or an object should be.
      throw FormatException('The NPC file is damaged: $error');
    }

    if (npcs.isEmpty) {
      throw const FormatException('The NPC file holds no NPCs.');
    }

    return npcs;
  }

  List<Npc> decodeBytes(Uint8List bytes) {
    final String source;

    try {
      source = utf8.decode(bytes);
    } on FormatException {
      throw const FormatException('The file is not text.');
    }

    return decode(source);
  }

  // -- Writing --------------------------------------------------------------

  _Json _npc(Npc npc) => {
    'description': npc.description,
    'favoredStunts': npc.favoredStunts,
    'powers': [
      for (final power in npc.powers)
        {'name': power.name, 'description': power.description},
    ],
    'customStunts': [for (final stunt in npc.customStunts) _stunt(stunt)],
    'customSpells': [for (final spell in npc.customSpells) _spell(spell)],
    'defenseOverride': ?npc.defenseOverride,
    'speedOverride': ?npc.speedOverride,
    'armorRatingOverride': ?npc.armorRatingOverride,
    'sharesRolls': npc.sharesRolls,
    'isSaved': npc.isSaved,
    'character': jsonDecode(_characterCodec.encode(npc.character)),
  };

  _Json _stunt(NpcStunt stunt) => {
    'id': stunt.id,
    'name': stunt.name,
    'description': stunt.description,
    'cost': stunt.cost,
    'isScalable': stunt.isScalable,
    'kind': stunt.kind.name,
  };

  _Json _spell(Spell spell) {
    final roll = spell.roll;

    return {
      'name': spell.customName ?? '',
      'description': spell.customDescription ?? '',
      'school': spell.school.name,
      'type': spell.type.name,
      'manaCost': spell.manaCost,
      'castingTime': spell.castingTime.id,
      'targetNumber': spell.targetNumber,
      if (roll != null)
        'roll': {
          'kind': roll.kind.name,
          'dice': roll.diceCount,
          'bonus': roll.bonus,
          'attribute': ?roll.attribute,
          'penetrating': roll.isPenetrating,
        },
    };
  }

  // -- Reading --------------------------------------------------------------

  // A missing or mistyped value of the NPC's own fields falls back to the
  // blank NPC's one, so a hand-edited file still opens. The hero sheet is
  // read as strictly as a character file.
  Npc _readNpc(_Json json) {
    final character = _characterCodec
        .decode(jsonEncode(json['character']))
        .copyWith(id: const Uuid().v4());

    final npc = Npc(
      character: character,
      description: _string(json['description']),
      favoredStunts: _string(json['favoredStunts']),
      powers: [
        for (final power in _list(json['powers']))
          if (power is _Json)
            NpcPower(
              name: _string(power['name']),
              description: _string(power['description']),
            ),
      ],
      customStunts: _readStunts(json['customStunts']),
      customSpells: [
        for (final spell in _list(json['customSpells']))
          if (spell is _Json) readSpell(spell),
      ],
      defenseOverride: _intOrNull(json['defenseOverride']),
      speedOverride: _intOrNull(json['speedOverride']),
      armorRatingOverride: _intOrNull(json['armorRatingOverride']),
      sharesRolls: json['sharesRolls'] is bool
          ? json['sharesRolls'] as bool
          : true,
      isSaved: json['isSaved'] is bool ? json['isSaved'] as bool : true,
    );

    return _hasFavoriteStunts(json) ? npc : _withFavoredStuntsRead(npc);
  }

  // False for a file exported before favourite stunts were kept on the hero
  // sheet: they are only named in the text of 'favoredStunts'.
  static bool _hasFavoriteStunts(_Json json) {
    final file = json['character'];
    final character = file is _Json ? file['character'] : null;

    return character is _Json && character.containsKey('favoriteStuntIds');
  }

  static Npc _withFavoredStuntsRead(Npc npc) {
    final favored = FavoredStuntsReader.read(
      npc.favoredStunts,
      customStunts: npc.customStunts,
    );

    return npc.copyWith(
      favoredStunts: favored.rest,
      character: npc.character.copyWith(favoriteStuntIds: favored.stuntIds),
    );
  }

  // Custom stunts keep their ids, as the favourite stunts point to them. A
  // missing, foreign or repeated id gives way to a new one.
  static List<NpcStunt> _readStunts(Object? json) {
    final ids = <String>{};

    return [
      for (final stunt in _list(json))
        if (stunt is _Json)
          NpcStunt(
            id: switch (stunt['id']) {
              final String id when id.startsWith('custom_') && ids.add(id) =>
                id,
              _ => null,
            },
            name: _string(stunt['name']),
            description: _string(stunt['description']),
            cost: max(1, _int(stunt['cost'])),
            isScalable: stunt['isScalable'] == true,
            kind: _byName(
              NpcStuntKind.values,
              stunt['kind'],
              NpcStuntKind.combat,
            ),
          ),
    ];
  }

  // A custom spell, with a fresh id.
  static Spell readSpell(Map<String, dynamic> json) {
    final roll = json['roll'];

    return Spell(
      id: newCustomSpellId(),
      customName: _string(json['name']),
      customDescription: _string(json['description']),
      school: _byName(SpellSchool.values, json['school'], SpellSchool.spirit),
      type: _byName(SpellType.values, json['type'], SpellType.attack),
      manaCost: _int(json['manaCost']),
      castingTime: SpellCastingTime.values.firstWhere(
        (time) => time.id == json['castingTime'],
        orElse: () => SpellCastingTime.majorAction,
      ),
      targetNumber: _int(json['targetNumber']),
      roll: roll is _Json && _int(roll['dice']) > 0
          ? roll['kind'] == SpellRollKind.healing.name
                ? SpellRoll.healing(
                    _int(roll['dice']),
                    bonus: _int(roll['bonus']),
                    attribute: _stringOrNull(roll['attribute']),
                  )
                : SpellRoll.damage(
                    _int(roll['dice']),
                    bonus: _int(roll['bonus']),
                    attribute: _stringOrNull(roll['attribute']),
                    isPenetrating: roll['penetrating'] == true,
                  )
          : null,
    );
  }

  // Ids of custom spells start with "custom_", so they never meet the id of
  // a catalog spell.
  static String newCustomSpellId() => 'custom_${const Uuid().v4()}';

  static T _byName<T extends Enum>(List<T> values, Object? name, T fallback) =>
      values.firstWhere((value) => value.name == name, orElse: () => fallback);

  static String _string(Object? value) => value is String ? value : '';

  static String? _stringOrNull(Object? value) => value is String ? value : null;

  static int _int(Object? value) => value is int ? value : 0;

  static int? _intOrNull(Object? value) => value is int ? value : null;

  static List<Object?> _list(Object? value) => value is List ? value : const [];
}
