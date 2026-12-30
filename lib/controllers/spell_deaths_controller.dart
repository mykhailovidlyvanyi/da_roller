//lib/controllers/spell_deaths_controller.dart

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/device_heroes.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/controllers/target_action_resolver.dart';
import 'package:da_roller/controllers/target_tests_controller.dart';
import 'package:da_roller/data/spells/spell_effects.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/battle_rules.dart';
import 'package:da_roller/models/battle_map/spell_death.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/models/character/character.dart';
import 'package:da_roller/models/dm/spared_hit.dart';
import 'package:da_roller/models/table/target_test_event.dart';
import 'package:da_roller/services/spell_roll_service.dart';

// What becomes of the deaths some spells answer to. The game master confirms them here,
// and the device with the sheet of the dead one gives the mages what the death is worth:
// only a finished number leaves it. The blasts and the rest are for the casters to roll,
// see SpellTurnService. It works whatever screen is open.
class SpellDeathsController extends ChangeNotifier {
  final BattleMapController battleMap;
  final NpcRosterController npcs;
  final DeviceHeroes heroes;
  final TargetTestsController tests;

  // See BattleRules.resolvesAttacks.
  final bool resolvesAttacks;

  // The hits of ordinary weapons on spirits, for the game master to look at.
  final List<SparedHit> _sparedHits = [];

  bool _isGiving = false;
  bool _isDisposed = false;

  SpellDeathsController({
    required this.battleMap,
    required this.npcs,
    required this.heroes,
    required this.tests,
    this.resolvesAttacks = BattleRules.resolvesAttacks,
  }) {
    battleMap.addListener(_onMapChanged);
    npcs
      ..onHitSpared = _onHitSpared
      ..addListener(_giveLater);
  }

  // The first death the game master has to tell of. The others wait for their turn.
  SpellDeath? get awaited =>
      battleMap.map.deaths.where((death) => death.isAwaited).firstOrNull;

  List<SparedHit> get sparedHits => List.unmodifiable(_sparedHits);

  // The spells answer to the death. [spiritNameOf] names the spirit of the one with a
  // name.
  void confirm(
    SpellDeath death, {
    required String Function(String name) spiritNameOf,
  }) {
    final dead = battleMap.map.tokenById(death.tokenId);
    final raises = death.reactions.any(
      (reaction) =>
          spellEffectRules[reaction.effect.ruleId]?.death?.result ==
          SpellDeathResult.spirit,
    );
    final spirit = dead == null || !raises
        ? null
        : (tokenId: const Uuid().v4(), name: spiritNameOf(dead.label));
    final copy = spirit == null ? null : npcs.copyOf(dead!);

    // First, as whoever hears of the token may ask for its sheet.
    if (spirit != null && copy != null) {
      // It rises on its feet, however the dead one lay.
      copy.character.combat.isProne = false;
      npcs.startCopy(spirit.tokenId, copy);
    }
    battleMap.perform(
      SettleSpellDeath(death.id, isConfirmed: true, spirit: spirit),
      by: const BattleMapActor.gameMaster(),
    );
  }

  void decline(SpellDeath death) => battleMap.perform(
    SettleSpellDeath(death.id, isConfirmed: false),
    by: const BattleMapActor.gameMaster(),
  );

  // -- Hits on spirits --------------------------------------------------------

  void _onHitSpared(SparedHit hit) {
    _sparedHits
      ..removeWhere((old) => old.key == hit.replacedKey || old.key == hit.key)
      ..add(hit);
    _notifyLater();
  }

  // The hit hurts the spirit after all.
  void countHit(SparedHit hit) {
    if (!_sparedHits.remove(hit)) return;

    hit.count();
    notifyListeners();
  }

  void dismissHit(SparedHit hit) {
    if (_sparedHits.remove(hit)) notifyListeners();
  }

  // The map may be telling of the change the hit has come with.
  void _notifyLater() => scheduleMicrotask(() {
    if (!_isDisposed) notifyListeners();
  });

  // -- What a death gives -----------------------------------------------------

  void _onMapChanged() {
    final map = battleMap.map;
    final had = _sparedHits.length;
    _sparedHits.removeWhere(
      (hit) =>
          hit.turnId != battleMap.turnId ||
          map.tokenById(hit.target.tokenId) == null,
    );
    if (_sparedHits.length != had) _notifyLater();
    _giveLater();
  }

  // Not at once: the map may be telling of a change now.
  void _giveLater() {
    if (_isGiving) return;

    _isGiving = true;
    scheduleMicrotask(() {
      _isGiving = false;
      if (!_isDisposed) _give();
    });
  }

  void _give() {
    for (final death in battleMap.map.deaths) {
      if (death.stage != SpellDeathStage.confirmed) continue;

      final dead = battleMap.map.tokenById(death.tokenId);
      final sheet = dead == null ? null : _sheetOf(dead);
      if (dead == null || sheet == null) continue;

      for (final DeathReaction(:effect) in death.reactions) {
        final result = spellEffectRules[effect.ruleId]?.death?.result;
        if (result?.isGain ?? false) {
          _giveFrom(death, dead, sheet, effect, result!);
        }
      }
    }
  }

  // Null for one whose sheet is on another device.
  Character? _sheetOf(BattleMapToken token) => switch (token.kind) {
    BattleMapTokenKind.hero => heroes.byId(token.sourceId),
    BattleMapTokenKind.npc => npcs.copyOf(token)?.character,
  };

  // Once the table has taken the action, as another device with the same sheet may have
  // been first.
  void _giveFrom(
    SpellDeath death,
    BattleMapToken dead,
    Character sheet,
    SpellEffect effect,
    SpellDeathResult result,
  ) {
    final mage = battleMap.map.tokenById(effect.targetId);
    final turnId = battleMap.turnId;
    // Of its own: a hero may die twice in a turn.
    final id = const Uuid().v4();
    final isHealth = result == SpellDeathResult.health;
    final amount = max(
      1,
      SpellRollService.attributeValue(
        sheet.attributes,
        isHealth ? 'CONSTITUTION' : SpellRollService.magicAttribute,
      ),
    );

    battleMap.perform(
      UseDeathReaction(death.id, castId: effect.castId),
      by: switch (dead.kind) {
        BattleMapTokenKind.hero => BattleMapActor.hero(dead.sourceId),
        BattleMapTokenKind.npc => const BattleMapActor.gameMaster(),
      },
      onSettled: (stands, _) {
        if (!stands || mage == null || !resolvesAttacks || _isDisposed) return;

        final target = TargetActionResolver.targetOf(mage);
        if (isHealth) {
          tests.giveHealth(
            HealthGiven(id: id, target: target, amount: amount, turnId: turnId),
          );
        } else {
          tests.changeMana(
            ManaChanged(id: id, target: target, amount: amount, turnId: turnId),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    battleMap.removeListener(_onMapChanged);
    npcs.removeListener(_giveLater);
    super.dispose();
  }
}
