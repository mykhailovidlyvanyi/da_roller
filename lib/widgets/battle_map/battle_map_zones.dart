//lib/widgets/battle_map/battle_map_zones.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spell_zones.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/spell_zone.dart';
import 'package:da_roller/models/spells/spell_area.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_painters.dart';
import 'package:da_roller/widgets/battle_map/effects/hex_area.dart';
import 'package:da_roller/widgets/battle_map/hex_layout.dart';

// Whether [actor] may end [zone] and set it on fire.
bool _controls(BattleMap map, SpellZone zone, BattleMapActor actor) {
  final caster = map.tokenById(zone.casterId);
  return actor.isGameMaster || caster != null && actor.controls(caster);
}

// The zones [actor] knows of. One that is hidden the others see once it works.
List<SpellZone> visibleZones(BattleMap map, BattleMapActor actor) => [
  for (final zone in map.zones)
    if (zone.isUsed ||
        !(spellZoneRules[zone.spellId]?.isHidden ?? false) ||
        _controls(map, zone, actor))
      zone,
];

Color _colorOf(SpellZone zone) {
  final rule = spellZoneRules[zone.spellId];

  return zone.isBurning || zone.spellId == 'inferno'
      ? AppColors.damageRoll
      : rule?.affects == AreaSide.allies
      ? AppColors.mapSupport
      : AppColors.mana;
}

String _nameOf(SpellZone zone, AppLocalizations l10n) =>
    switch (findSpellById(zone.spellId)) {
      final spell? => getSpellName(spell, l10n.localeName),
      null => zone.spellId,
    };

// "Tempest, 2 rounds".
String _labelOf(BattleMap map, SpellZone zone, AppLocalizations l10n) => [
  _nameOf(zone, l10n),
  switch (map.roundsLeftOf(zone)) {
    0 => l10n.zoneAwaitsUpkeep,
    final rounds? => l10n.spellRounds(rounds),
    null => null,
  },
].nonNulls.join(', ');

// The zones of the spells under the tokens, each with its name and how long it lasts.
class BattleMapZones extends StatelessWidget {
  static const _labelWidth = 260.0;
  static const _labelHeight = 20.0;

  final BattleMap map;
  final List<SpellZone> zones;

  const BattleMapZones({super.key, required this.map, required this.zones});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Zones around one place have their labels one under another.
    final labelTops = <Offset>{};

    Offset placeOf(SpellZone zone) {
      final center = HexLayout.centerOf(map.centerOf(zone)!);
      final top =
          center.dy -
          (zone.radius ~/ BattleMap.metersPerCell) * HexLayout.radius * 1.5;
      var place = Offset(center.dx, top.clamp(0, HexLayout.mapSize.height));
      while (!labelTops.add(place)) {
        place += const Offset(0, _labelHeight);
      }
      return place;
    }

    final shown = [
      for (final zone in zones)
        if (map.centerOf(zone) != null) zone,
    ];
    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // TODO: Show how a glyph goes off with an effect that spreads over all of the
          // zone it works in, for Glyph of Neutralization from 2 metres to 10.
          for (final zone in shown)
            Positioned.fill(
              child: Opacity(
                // It does not work until its upkeep is paid.
                opacity: map.roundsLeftOf(zone) == 0 ? 0.4 : 1,
                child: CustomPaint(
                  key: ValueKey('map-zone-${zone.castId}'),
                  painter: BattleMapZonePainter(
                    cells: HexArea.around(
                      map.centerOf(zone)!,
                      zone.radius ~/ BattleMap.metersPerCell,
                    ).toSet(),
                    color: _colorOf(zone),
                  ),
                ),
              ),
            ),
          for (final zone in shown)
            if (placeOf(zone) case final place)
              Positioned(
                left: place.dx - _labelWidth / 2,
                top: place.dy,
                width: _labelWidth,
                child: Text(
                  _labelOf(map, zone, l10n),
                  key: ValueKey('map-zone-label-${zone.castId}'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _colorOf(zone),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    shadows: const [
                      Shadow(color: AppColors.background, blurRadius: 4),
                      Shadow(color: AppColors.background, blurRadius: 4),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// The zones [actor] may end, each with a cross, and with a button for one that can be
// set on fire. The game master may end them all.
class ZoneControls extends StatelessWidget {
  static const double width = 260;

  final BattleMap map;
  final BattleMapActor actor;
  final ValueChanged<SpellZone> onRemove;
  final ValueChanged<SpellZone> onIgnite;

  // The stunt points a zone gives when it is ended now, and what ends it for them, see
  // SpellCastsController.pointsOf.
  final int? Function(SpellZone zone)? pointsOf;
  final ValueChanged<SpellZone>? onDismissForPoints;

  const ZoneControls({
    super.key,
    required this.map,
    required this.actor,
    required this.onRemove,
    required this.onIgnite,
    this.pointsOf,
    this.onDismissForPoints,
  });

  @override
  Widget build(BuildContext context) {
    final own = [
      for (final zone in map.zones)
        if (_controls(map, zone, actor)) zone,
    ];
    if (own.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    return Container(
      key: const ValueKey('zone-controls'),
      width: width,
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.zonesTitle,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              for (final zone in own) _buildZone(zone, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZone(SpellZone zone, AppLocalizations l10n) {
    final canBurn =
        spellZoneRules[zone.spellId]?.fire != null && !zone.isBurning;

    return Row(
      children: [
        Expanded(
          child: Text(
            _labelOf(map, zone, l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _colorOf(zone), fontSize: 13),
          ),
        ),
        if (canBurn)
          Tooltip(
            message: l10n.zoneIgniteTooltip,
            child: TextButton(
              key: ValueKey('ignite-zone-${zone.castId}'),
              onPressed: () => onIgnite(zone),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.damageRoll,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(l10n.zoneIgnite),
            ),
          ),
        if (pointsOf?.call(zone) case final points?)
          Tooltip(
            message: l10n.bloomDismissTooltip,
            child: TextButton(
              key: ValueKey('dismiss-zone-${zone.castId}'),
              onPressed: () => onDismissForPoints?.call(zone),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(l10n.bloomDismiss(points)),
            ),
          ),
        IconButton(
          key: ValueKey('remove-zone-${zone.castId}'),
          tooltip: l10n.zoneRemove(_nameOf(zone, l10n)),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 32, height: 32),
          onPressed: () => onRemove(zone),
          icon: const Icon(Icons.close, size: 16),
        ),
      ],
    );
  }
}
