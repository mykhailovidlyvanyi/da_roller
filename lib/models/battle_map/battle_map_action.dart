//lib/models/battle_map/battle_map_action.dart

import 'package:uuid/uuid.dart';

import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/battle_map/initiative_roll.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';

// One change of the battle map. BattleMap.apply decides whether it is
// allowed and what comes out of it.
sealed class BattleMapAction {
  // Whether it counts even when the turn it was made in was taken back.
  bool get isLasting => false;

  const BattleMapAction();
}

// Puts a hero or one more copy of an NPC into its spawn zone.
class AddBattleMapToken extends BattleMapAction {
  final String tokenId;
  final BattleMapTokenKind kind;
  final String sourceId;
  final String name;

  // The Health of an NPC copy, see BattleMapToken. Null for a hero.
  final int? health;
  final int? maxHealth;

  // See BattleMapToken.hasMana.
  final bool hasMana;

  // Where the token is wanted and its number, see BattleMapToken. When they
  // are taken by then, or null, the map gives it the next free ones.
  final HexCell? cell;
  final int? number;

  AddBattleMapToken({
    String? tokenId,
    required this.kind,
    required this.sourceId,
    required this.name,
    this.health,
    this.maxHealth,
    this.hasMana = false,
    this.cell,
    this.number,
  }) : tokenId = tokenId ?? const Uuid().v4();
}

class MoveBattleMapToken extends BattleMapAction {
  final String tokenId;
  final HexCell to;

  const MoveBattleMapToken({required this.tokenId, required this.to});
}

// Changes the Health of a token that has its own: takes it off for the damage
// of a hit, below 0, and gives it back above 0, as when a reroll deals less.
// Anyone may, as anyone may attack the token.
class ChangeBattleMapTokenHealth extends BattleMapAction {
  final String tokenId;
  final int change;

  // The spell whose damage it is, for those that answer to their own damage only. Null
  // for all the rest, the blast of such a spell too.
  final String? spellId;

  const ChangeBattleMapTokenHealth({
    required this.tokenId,
    required this.change,
    this.spellId,
  });
}

// Sets the Health of a copy of an NPC and the most of it, as its sheet does.
// Only the game master may.
class SetBattleMapTokenHealth extends BattleMapAction {
  final String tokenId;
  final int health;
  final int maxHealth;

  const SetBattleMapTokenHealth({
    required this.tokenId,
    required this.health,
    required this.maxHealth,
  });
}

class RemoveBattleMapToken extends BattleMapAction {
  final String tokenId;

  const RemoveBattleMapToken(this.tokenId);
}

// Takes every copy of a deleted NPC off the map. Nothing brings them back, see
// BattleMapController.
class RemoveNpcFromBattleMap extends BattleMapAction {
  @override
  bool get isLasting => true;

  final String npcId;

  const RemoveNpcFromBattleMap(this.npcId);
}

// Moves the token to a side of the fight, see BattleMapToken.side. Only the game master
// may.
class SetBattleMapTokenSide extends BattleMapAction {
  final String tokenId;
  final BattleMapSide side;

  const SetBattleMapTokenSide({required this.tokenId, required this.side});
}

// Takes every token off the map.
class ClearBattleMap extends BattleMapAction {
  @override
  bool get isLasting => true;

  const ClearBattleMap();
}

// Puts the effects of one cast on its targets, but for those on whom the spell works
// already, whoever has cast it. The one who holds the token of the caster may.
class PutSpellEffects extends BattleMapAction {
  final List<SpellEffect> effects;

  PutSpellEffects(Iterable<SpellEffect> effects)
    : effects = List.unmodifiable(effects);
}

// Tells how many rounds the cast [castId] still has on all its targets, or its zone,
// as when its upkeep is paid. The one who holds the token of the caster may.
class SetSpellEffectRounds extends BattleMapAction {
  final String castId;
  final int rounds;

  // See SpellEffect.hasUpkeep.
  final bool hasUpkeep;

  const SetSpellEffectRounds({
    required this.castId,
    required this.rounds,
    required this.hasUpkeep,
  });
}

// Ends the cast [castId] on [targetId], or on all its targets and with its zone when
// it is null. The one who holds the token of the caster may.
class RemoveSpellEffects extends BattleMapAction {
  final String castId;
  final String? targetId;

  // Whether nobody has taken it off: its time is over, or another spell of the caster
  // has taken its place. The deaths it has answered to still count then.
  final bool isOverByItself;

  const RemoveSpellEffects(
    this.castId, {
    this.targetId,
    this.isOverByItself = false,
  });
}

// One spell on one target, or a zone when [targetId] is null.
typedef DispelledSpell = ({String castId, String? targetId});

// The one with the token [casterId] has dispelled the spells of others, or their own.
// The one who holds that token may.
class DispelSpells extends BattleMapAction {
  final String casterId;
  final List<DispelledSpell> spells;

  const DispelSpells({required this.casterId, required this.spells});
}

// The target [targetId] has tried to break free of the cast [castId], or has got rid
// of it without a test, as when damage wakes them. The one who holds the token of the
// target may: the caster may be away.
class ResistSpellEffect extends BattleMapAction {
  final String castId;
  final String targetId;

  // The turn of the target it was done in, by Combatant.turns. Null when it does not
  // depend on their turn.
  final int? turn;

  final bool hasPassed;

  // Whether the target who has passed keeps what SpellEffectRule.resisted gives.
  final bool staysResisted;

  // Whether the failed test may still be made again: another ResistSpellEffect then
  // tells how it came out.
  final bool canReroll;

  const ResistSpellEffect({
    required this.castId,
    required this.targetId,
    required this.turn,
    required this.hasPassed,
    this.staysResisted = false,
    this.canReroll = false,
  });
}

// The caster of [castId] has rolled the damage or the healing it does in the turn
// [turn] of the target, by Combatant.turns. The one who holds the token of the caster
// may.
class UseSpellEffectRoll extends BattleMapAction {
  final String castId;
  final String targetId;
  final int turn;

  const UseSpellEffectRoll({
    required this.castId,
    required this.targetId,
    required this.turn,
  });
}

// Puts a spell in a place of the map, or around its caster. The one who holds the token
// of the caster may.
class PutSpellZone extends BattleMapAction {
  final SpellZone zone;

  const PutSpellZone(this.zone);
}

// Sets the zone of [castId] on fire. The one who holds the token of the caster may.
class IgniteSpellZone extends BattleMapAction {
  final String castId;

  const IgniteSpellZone(this.castId);
}

// The Spell Shield of the token [targetId] has paid for the zone of [castId], see
// SpellZone.paidShields. The one who holds that token may.
class ShieldFromSpellZone extends BattleMapAction {
  final String castId;
  final String targetId;

  const ShieldFromSpellZone(this.castId, {required this.targetId});
}

// The target of the event [eventId], see SpellZoneEvent, has made its test. The one who
// holds the token of the target may.
class SettleSpellZoneTest extends BattleMapAction {
  final String eventId;
  final bool hasPassed;

  // Whether the failed test may still be made again: another SettleSpellZoneTest then
  // tells how it came out.
  final bool canReroll;

  // How long what the zone leaves lasts, see SpellEffectRule.roundsDie. Null for one
  // with no die.
  final int? rounds;

  const SettleSpellZoneTest({
    required this.eventId,
    required this.hasPassed,
    this.canReroll = false,
    this.rounds,
  });
}

// The caster has rolled the damage of the events [eventIds], one roll for all of them.
// The one who holds the token of the caster may.
class UseSpellZoneRoll extends BattleMapAction {
  final List<String> eventIds;

  UseSpellZoneRoll(Iterable<String> eventIds)
    : eventIds = List.unmodifiable(eventIds);
}

// The game master takes an event off the map, as when they have dealt with it or it
// should not have happened.
class DismissSpellZoneEvent extends BattleMapAction {
  final String eventId;

  const DismissSpellZoneEvent(this.eventId);
}

// The Health of the hero [targetId] has fallen so low that the spell [castId] on them
// works, see SpellWardRule, or is no longer that low when not [isFired]. The one who holds the token of the hero may: the map knows
// only the Health of the NPCs.
class FireSpellWard extends BattleMapAction {
  final String castId;
  final String targetId;

  final bool isFired;

  const FireSpellWard(
    this.castId, {
    required this.targetId,
    this.isFired = true,
  });
}

// The caster of [castId] has rolled what it gives [targetId], and the spell is over. The
// one who holds the token of the caster may.
class UseSpellWard extends BattleMapAction {
  final String castId;
  final String targetId;

  const UseSpellWard(this.castId, {required this.targetId});
}

// The damage of [spellId] has brought the hero [tokenId] to 0 Health, or they are above
// it again when it is null. The one who holds the token of the hero may.
class TellHeroDying extends BattleMapAction {
  final String tokenId;
  final String? spellId;

  const TellHeroDying(this.tokenId, {required this.spellId});
}

// The game master tells that the hero [tokenId] is dead.
class MarkHeroDead extends BattleMapAction {
  final String tokenId;

  const MarkHeroDead(this.tokenId);
}

// The Health of the hero of [tokenId], whose death the game master has marked, has risen,
// so they may be marked again. The one who holds the token may.
class TellHeroRisen extends BattleMapAction {
  final String tokenId;

  const TellHeroRisen(this.tokenId);
}

// The game master confirms the death [deathId], see SpellDeath.id, or declines it: then
// no spell answers to it.
class SettleSpellDeath extends BattleMapAction {
  final String deathId;
  final bool isConfirmed;

  // The token of the spirit that rises and its name. Null when none does.
  final ({String tokenId, String name})? spirit;

  const SettleSpellDeath(
    this.deathId, {
    required this.isConfirmed,
    this.spirit,
  });
}

// What the spell [castId] does after the confirmed death [deathId] is done: its blast is
// rolled, it has gone on to [nextTargetId], or the mage gets what the death gives. The
// one who holds the token of the caster may, and the owner of the dead one for the last
// of these.
class UseDeathReaction extends BattleMapAction {
  final String deathId;
  final String castId;

  // Null for a spell that goes nowhere.
  final String? nextTargetId;

  // Whether it comes to nothing.
  final bool isDropped;

  const UseDeathReaction(
    this.deathId, {
    required this.castId,
    this.nextTargetId,
    this.isDropped = false,
  });
}

// Which way a spell moves the tokens, along the straight line through [center] of
// MoveTokensBySpell.
enum SpellMove {
  // Away from the middle for so many metres.
  away,

  // Away from the middle until they are so many metres from it.
  toEdge,

  // To the middle, as near as they can come.
  toMiddle,
}

// The cast [castId] moves [targetIds]. Each of them goes straight and stops before
// a taken hexagon or the end of the map. It is no walk of theirs, so the one who holds
// the token of the caster may.
class MoveTokensBySpell extends BattleMapAction {
  final String castId;
  final String spellId;
  final String casterId;
  final HexCell center;
  final SpellMove move;
  final int meters;
  final List<String> targetIds;

  MoveTokensBySpell({
    required this.castId,
    required this.spellId,
    required this.casterId,
    required this.center,
    required this.move,
    this.meters = 0,
    required Iterable<String> targetIds,
  }) : targetIds = List.unmodifiable(targetIds);
}

// One change of the fight on the map, see Encounter. Only RewindTurn changes the
// tokens too.
sealed class EncounterAction extends BattleMapAction {
  const EncounterAction();
}

// The one who holds the token rolled initiative. The first roll starts the
// encounter.
class RollInitiative extends EncounterAction {
  // The id of the encounter this roll starts, when none goes on.
  final String encounterId;
  final String tokenId;
  final InitiativeRoll roll;

  // Whether it takes the place of the first roll. Any other second roll changes
  // nothing.
  final bool isReroll;

  RollInitiative({
    String? encounterId,
    required this.tokenId,
    required this.roll,
    this.isReroll = false,
  }) : encounterId = encounterId ?? const Uuid().v4();
}

// Begins the first round. Only the game master may do this and what follows, but
// for the end of a turn, its rewind and Seize the Initiative.
class BeginEncounter extends EncounterAction {
  const BeginEncounter();
}

class EndEncounter extends EncounterAction {
  @override
  bool get isLasting => true;

  const EndEncounter();
}

// Ends the turn [turn], see Encounter.turn. The one whose turn it is may too.
class EndTurn extends EncounterAction {
  final int turn;

  const EndTurn(this.turn);
}

// Gives the turn back to the one who had it before the turn [turn].
class StepTurnBack extends EncounterAction {
  final int turn;

  const StepTurnBack(this.turn);
}

// Takes back all that was done in the turn [turn], by the others too, and starts
// it again. The one whose turn it is may too.
class RewindTurn extends EncounterAction {
  final int turn;

  // The map as it was when the turn started, with the fight on it: a device that
  // came in the middle of the turn does not know it.
  final BattleMap start;

  const RewindTurn(this.turn, {required this.start});
}

// The stunt: the one who holds the token puts it first.
class SeizeInitiative extends EncounterAction {
  final String tokenId;

  const SeizeInitiative(this.tokenId);
}

class SetInitiative extends EncounterAction {
  final String tokenId;
  final int total;

  const SetInitiative({required this.tokenId, required this.total});
}

// Puts the token right before [beforeId], or last when it is null.
class PlaceInOrder extends EncounterAction {
  final String tokenId;
  final String? beforeId;

  const PlaceInOrder({required this.tokenId, this.beforeId});
}

// The ones that tie with the token stay in the order they stand in.
class SettleInitiativeTie extends EncounterAction {
  final String tokenId;

  const SettleInitiativeTie(this.tokenId);
}
