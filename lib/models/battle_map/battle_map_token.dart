//lib/models/battle_map/battle_map_token.dart

import 'dart:math';

import 'package:da_roller/models/battle_map/hex_cell.dart';

enum BattleMapTokenKind { hero, npc }

// For whom a token fights, whoever plays it: with the players or against them. A spell
// has its allies on the side of its caster, and its enemies on the other one.
enum BattleMapSide {
  players,
  enemies;

  // Where the tokens stand until the game master moves them.
  static BattleMapSide defaultOf(BattleMapTokenKind kind) => switch (kind) {
    BattleMapTokenKind.hero => players,
    BattleMapTokenKind.npc => enemies,
  };
}

// A hero or a copy of an NPC standing on the battle map.
class BattleMapToken {
  final String id;
  final BattleMapTokenKind kind;

  // Id of the character or of the NPC the token stands for. Copies of one
  // NPC share it.
  final String sourceId;

  // The name at the time the token was added.
  final String name;

  // Tells tokens apart: NPCs of the same name by their label, heroes by
  // their colour. Starts at 1.
  final int number;

  final HexCell cell;

  // Health of a copy of an NPC, its own: hits on one copy leave the others
  // and the sheet of the NPC as they are. Null for a hero, whose Health is
  // on their sheet.
  final int? health;
  final int? maxHealth;

  // Whether they have Mana, for the spells that work only on those who do. How much
  // of it is on their sheet.
  final bool hasMana;

  // Whether the game master has moved it to the side it does not have by default: a
  // hireling of the heroes, or a hero against them.
  final bool isOnOtherSide;

  // Whether it is the spirit of a dead one, raised by a spell. Ordinary weapons do not
  // hurt it, and it is gone with the effect of that spell on it, see
  // SpellEffectPart.spirit.
  final bool isSpirit;

  const BattleMapToken({
    required this.id,
    required this.kind,
    required this.sourceId,
    required this.name,
    required this.cell,
    this.number = 1,
    this.health,
    this.maxHealth,
    this.hasMana = false,
    this.isOnOtherSide = false,
    this.isSpirit = false,
  });

  // The first NPC goes without a number: "Genlock", then "Genlock 2".
  String get label =>
      kind == BattleMapTokenKind.hero || number == 1 ? name : '$name $number';

  BattleMapSide get side => switch (BattleMapSide.defaultOf(kind)) {
    final side when !isOnOtherSide => side,
    BattleMapSide.players => BattleMapSide.enemies,
    BattleMapSide.enemies => BattleMapSide.players,
  };

  // Out of the fight: it has Health of its own, and none of it is left.
  bool get isDefeated => health == 0 && (maxHealth ?? 0) > 0;

  BattleMapToken movedTo(HexCell cell) => _copy(cell: cell);

  BattleMapToken onSide(BattleMapSide side) =>
      _copy(isOnOtherSide: side != BattleMapSide.defaultOf(kind));

  // With [change] more Health, from 0 to the maximum. Null for a token with
  // no Health of its own.
  BattleMapToken? withHealthChangedBy(int change) {
    final health = this.health;
    final maxHealth = this.maxHealth;
    if (health == null || maxHealth == null) return null;

    return _copy(health: (health + change).clamp(0, max(health, maxHealth)));
  }

  // Null for a token with no Health of its own.
  BattleMapToken? withHealth(int health, {required int maxHealth}) =>
      this.health == null ? null : _copy(health: health, maxHealth: maxHealth);

  BattleMapToken _copy({
    HexCell? cell,
    int? health,
    int? maxHealth,
    bool? isOnOtherSide,
  }) => BattleMapToken(
    id: id,
    kind: kind,
    sourceId: sourceId,
    name: name,
    number: number,
    cell: cell ?? this.cell,
    health: health ?? this.health,
    maxHealth: maxHealth ?? this.maxHealth,
    hasMana: hasMana,
    isOnOtherSide: isOnOtherSide ?? this.isOnOtherSide,
    isSpirit: isSpirit,
  );

  @override
  bool operator ==(Object other) =>
      other is BattleMapToken &&
      other.id == id &&
      other.kind == kind &&
      other.sourceId == sourceId &&
      other.name == name &&
      other.number == number &&
      other.cell == cell &&
      other.health == health &&
      other.maxHealth == maxHealth &&
      other.hasMana == hasMana &&
      other.isOnOtherSide == isOnOtherSide &&
      other.isSpirit == isSpirit;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    sourceId,
    name,
    number,
    cell,
    health,
    maxHealth,
    hasMana,
    isOnOtherSide,
    isSpirit,
  );
}
