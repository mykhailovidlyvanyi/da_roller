//lib/models/battle_map/battle_map_token.dart

import 'dart:math';

import 'package:da_roller/models/battle_map/hex_cell.dart';

enum BattleMapTokenKind { hero, npc }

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
  });

  // The first NPC goes without a number: "Genlock", then "Genlock 2".
  String get label =>
      kind == BattleMapTokenKind.hero || number == 1 ? name : '$name $number';

  // Out of the fight: it has Health of its own, and none of it is left.
  bool get isDefeated => health == 0 && (maxHealth ?? 0) > 0;

  BattleMapToken movedTo(HexCell cell) => _copy(cell: cell);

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

  BattleMapToken _copy({HexCell? cell, int? health, int? maxHealth}) =>
      BattleMapToken(
        id: id,
        kind: kind,
        sourceId: sourceId,
        name: name,
        number: number,
        cell: cell ?? this.cell,
        health: health ?? this.health,
        maxHealth: maxHealth ?? this.maxHealth,
        hasMana: hasMana,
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
      other.hasMana == hasMana;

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
  );
}
