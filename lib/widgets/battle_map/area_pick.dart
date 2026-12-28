//lib/widgets/battle_map/area_pick.dart

import 'package:da_roller/models/actions/reach_zone.dart';
import 'package:da_roller/models/battle_map/area_pick_request.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/battle_map/hex_cell.dart';
import 'package:da_roller/models/dice/roll_target.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/widgets/battle_map/effects/hex_area.dart';

// What the caster has picked so far for [request]. What it covers is worked out
// from the map as it is now, so it follows the tokens that move meanwhile.
class AreaPick {
  final AreaPickRequest request;

  // The middle of a circle, or where a strip points to. Null until it is picked.
  final HexCell? place;

  // The tokens whose mark the caster changed by hand. A new place forgets them.
  final Set<String> changedIds;

  // The tokens picked one by one, in order.
  final List<String> pickedIds;

  const AreaPick(
    this.request, {
    this.place,
    this.changedIds = const {},
    this.pickedIds = const [],
  });

  SpellArea get area => request.area;

  // The zones an area can be placed in, without how far its blast goes.
  Iterable<ReachZone> get _zones => request.reach.where(
    (zone) => switch (zone.kind) {
      ReachKind.attack || ReachKind.support => true,
      _ => false,
    },
  );

  // How far from the caster something can be picked. Null when there is nothing to
  // pick.
  int? get metersToPick => switch (area) {
    CircleAroundCaster() => null,
    StripFromCaster(:final length) => length,
    CircleAtPoint() || PickedTargets() => _zones.fold<int>(
      0,
      (farthest, zone) => zone.meters > farthest ? zone.meters : farthest,
    ),
  };

  bool get isHelpful =>
      request.reach.any((zone) => zone.kind == ReachKind.support);

  bool _reaches(HexCell cell, BattleMapToken caster) =>
      BattleMap.metersBetween(caster.cell, cell) <= (metersToPick ?? 0);

  // Whether there is something to cast on. An area may cover nobody.
  bool isReady(BattleMap map, BattleMapToken caster) => switch (area) {
    PickedTargets() => targetsOn(map, caster).isNotEmpty,
    _ => _placeOn(map, caster) != null,
  };

  // The caster may have moved since the place was picked, or its token may have
  // left it.
  HexCell? _placeOn(BattleMap map, BattleMapToken caster) {
    final place = this.place;

    return switch (area) {
      CircleAroundCaster() => caster.cell,
      StripFromCaster() => place == caster.cell ? null : place,
      CircleAtPoint(:final isAroundTarget) =>
        place != null &&
                _reaches(place, caster) &&
                (!isAroundTarget || _isOnTarget(place, map, caster))
            ? place
            : null,
      PickedTargets() => null,
    };
  }

  static bool _isOnTarget(HexCell cell, BattleMap map, BattleMapToken caster) =>
      cell != caster.cell && map.tokenAt(cell) != null;

  // The hexagons of the area. Empty until it has a place, and for targets picked
  // one by one.
  Set<HexCell> cellsOn(BattleMap map, BattleMapToken caster) {
    final place = _placeOn(map, caster);
    if (place == null) return const {};

    Set<HexCell> circle(int meters) =>
        HexArea.around(place, meters ~/ BattleMap.metersPerCell).toSet();

    return switch (area) {
      CircleAtPoint(:final radius) => circle(radius),
      CircleAroundCaster(:final radius) => circle(radius),
      StripFromCaster(:final length) => {
        for (final cell in HexArea.strip(
          caster.cell,
          place,
          length ~/ BattleMap.metersPerCell,
        ))
          if (BattleMap.contains(cell)) cell,
      },
      PickedTargets() => const {},
    };
  }

  // Those the cast would work on.
  List<BattleMapToken> targetsOn(BattleMap map, BattleMapToken caster) {
    if (area is PickedTargets) {
      return [
        for (final id in pickedIds)
          if (map.tokenById(id) case final token?
              when _reaches(token.cell, caster))
            token,
      ];
    }

    final cells = cellsOn(map, caster);
    // The one in the middle first, as the others may depend on them.
    final main = switch (area) {
      CircleAtPoint(isAroundTarget: true) => place,
      _ => null,
    };
    bool isTarget(BattleMapToken token) =>
        cells.contains(token.cell) &&
        _isMarked(token, caster) != changedIds.contains(token.id);

    return [
      for (final token in map.tokens)
        if (token.cell == main && isTarget(token)) token,
      for (final token in map.tokens)
        if (token.cell != main && isTarget(token)) token,
    ];
  }

  // Whom the area works on unless the caster changes it.
  bool _isMarked(BattleMapToken token, BattleMapToken caster) =>
      switch (area.affects) {
        AreaSide.everyone => true,
        AreaSide.enemies => token.kind != caster.kind,
        AreaSide.allies => token.kind == caster.kind,
      };

  // A tap on the field.
  AreaPick tapCell(HexCell cell, BattleMap map, BattleMapToken caster) {
    if (!BattleMap.contains(cell)) return this;

    final placed = AreaPick(request, place: cell);
    return switch (area) {
      CircleAtPoint() ||
      StripFromCaster() => placed._placeOn(map, caster) == null ? this : placed,
      CircleAroundCaster() || PickedTargets() => this,
    };
  }

  // A tap on a token picks it, changes its mark, or is a tap on its hexagon.
  AreaPick tapToken(
    BattleMapToken token,
    BattleMap map,
    BattleMapToken caster,
  ) {
    if (area is PickedTargets) return _pick(token, map, caster);

    if (area.affects.canBeChanged &&
        cellsOn(map, caster).contains(token.cell)) {
      return AreaPick(
        request,
        place: place,
        changedIds: changedIds.contains(token.id)
            ? changedIds.difference({token.id})
            : {...changedIds, token.id},
      );
    }
    return tapCell(token.cell, map, caster);
  }

  AreaPick _pick(BattleMapToken token, BattleMap map, BattleMapToken caster) {
    // Without those who are gone, so they take no room.
    final ids = [for (final one in targetsOn(map, caster)) one.id];

    if (ids.remove(token.id)) return AreaPick(request, pickedIds: ids);
    if (token.id == caster.id && !request.canPickSelf ||
        !_reaches(token.cell, caster) ||
        ids.length >= (request.maxTargets() ?? 0)) {
      return this;
    }
    return AreaPick(request, pickedIds: [...ids, token.id]);
  }

  static RollTarget rollTargetOf(BattleMapToken token) => RollTarget(
    name: token.label,
    tokenId: token.id,
    characterId: token.kind == BattleMapTokenKind.hero ? token.sourceId : null,
  );
}
