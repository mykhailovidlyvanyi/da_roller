//lib/widgets/battle_map/battle_map_gm_panel.dart

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/data/l10n/spell/spell_translations.dart';
import 'package:da_roller/data/spells/spells.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/models/battle_map/spell_effect.dart';
import 'package:da_roller/services/mana_service.dart';
import 'package:da_roller/widgets/battle_map/magical_effect_dialog.dart';
import 'package:uuid/uuid.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';
import 'package:da_roller/widgets/common/adaptive_draggable.dart';

// Over the left side of the field of the game master, in a SideDrawer: the NPCs to add, each as many times
// as needed, and the tokens on the map to take off. The tokens lie in two zones, one for
// each side of the fight, and are dragged from one to the other. The dice panel rolls for
// the open NPC, so it is marked here and a tap opens another one. The active
// token is marked too, and so is its target: a tap on a token makes it active,
// as a double tap on the map does.
class BattleMapGmPanel extends StatelessWidget {
  static const double width = 260;

  // The most of the height of the panel that the allies of the players take. The rest
  // of them scrolls.
  static const double alliesShare = 0.25;

  // Of the background of a marked row, so the text on it stays readable.
  static const double _markAlpha = 0.3;

  final BattleMapController controller;
  final NpcRosterController roster;
  final String? activeTokenId;
  final String? targetTokenId;

  // Opens the NPC at this place of the roster.
  final ValueChanged<int> onSelect;

  // Called with the id of a tapped token.
  final ValueChanged<String> onActivate;

  const BattleMapGmPanel({
    super.key,
    required this.controller,
    required this.roster,
    required this.activeTokenId,
    this.targetTokenId,
    required this.onSelect,
    required this.onActivate,
  });

  static const _gameMaster = BattleMapActor.gameMaster();

  static Color _markOf(BattleMapTokenKind kind) =>
      BattleMapTokenView.gmActiveColorOf(kind).withValues(alpha: _markAlpha);

  // Tokens of one character stand together, in the order they were added. The
  // character whose token has been on the map the longest goes first.
  static Iterable<BattleMapToken> _grouped(List<BattleMapToken> tokens) =>
      groupBy(tokens, (token) => (token.kind, token.sourceId)).values.flattened;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Material, so the ink of the rows shows.
    return Material(
      color: AppColors.surface,
      child: SizedBox(
        width: width,
        child: ListenableBuilder(
          listenable: Listenable.merge([controller, roster]),
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _zone(BattleMapSide.enemies, _buildEnemies(l10n)),
                ),
                if (controller.map.tokens.isNotEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * alliesShare,
                    ),
                    child: _zone(BattleMapSide.players, _buildAllies(l10n)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The part of the panel that takes the tokens dropped anywhere on it to [side].
  Widget _zone(BattleMapSide side, Widget child) => DragTarget<BattleMapToken>(
    key: ValueKey('token-side-${side.name}'),
    onWillAcceptWithDetails: (details) => details.data.side != side,
    onAcceptWithDetails: (details) => controller.perform(
      SetBattleMapTokenSide(tokenId: details.data.id, side: side),
      by: _gameMaster,
    ),
    // Material, so the ink of the rows shows over its colour.
    builder: (context, candidates, _) => Material(
      color: candidates.isEmpty ? AppColors.surface : AppColors.surfaceRaised,
      child: child,
    ),
  );

  List<Widget> _tokenRows(AppLocalizations l10n, BattleMapSide side) {
    final tokens = [
      for (final token in _grouped(controller.map.tokens))
        if (token.side == side) token,
    ];

    return [
      if (tokens.isEmpty) _Hint(l10n.battleMapEmptySide),
      for (final token in tokens) _tokenRow(l10n, token),
    ];
  }

  Widget _buildEnemies(AppLocalizations l10n) => ListView(
    padding: const EdgeInsets.symmetric(vertical: 8),
    children: [
      _Title(l10n.dmTitle),
      if (roster.npcs.isEmpty) _Hint(l10n.battleMapNoNpcs),
      for (final (index, npc) in roster.npcs.indexed) _npcRow(l10n, npc, index),
      if (controller.map.tokens.isNotEmpty) ...[
        const Divider(color: AppColors.divider),
        _Title(l10n.battleMapEnemies),
        ..._tokenRows(l10n, BattleMapSide.enemies),
      ],
    ],
  );

  // As high as its tokens need, see [alliesShare].
  Widget _buildAllies(AppLocalizations l10n) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Divider(height: 1, color: AppColors.divider),
      _Title(l10n.battleMapAllies),
      Flexible(
        child: ListView(
          primary: false,
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: _tokenRows(l10n, BattleMapSide.players),
        ),
      ),
    ],
  );

  Widget _npcRow(AppLocalizations l10n, Npc npc, int index) {
    final name = npc.name.trim().isEmpty ? l10n.npcUnnamed : npc.name.trim();

    return ListTile(
      dense: true,
      selected: index == roster.selectedIndex,
      selectedColor: AppColors.foreground,
      selectedTileColor: _markOf(BattleMapTokenKind.npc),
      onTap: () => onSelect(index),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        tooltip: l10n.battleMapAddNpc(name),
        icon: const Icon(Icons.add, color: AppColors.action),
        onPressed: () {
          final add = AddBattleMapToken(
            kind: BattleMapTokenKind.npc,
            sourceId: npc.id,
            name: name,
            health: npc.character.combat.currentHealth,
            maxHealth: npc.character.combat.maxHealth,
            hasMana: ManaService.hasMana(npc.character),
          );
          if (controller.perform(add, by: _gameMaster)) {
            roster.startCopy(add.tokenId, npc);
          }
        },
      ),
    );
  }

  // The spells on the token, each with a cross that ends it there: the sheets of the
  // heroes are not on this device. Null without any.
  Widget? _spellsOn(BattleMapToken token) {
    final effects = controller.map.effectsOn(token.id);
    if (effects.isEmpty) return null;

    String? nameOf(SpellEffect effect, String languageCode) =>
        effect.name ??
        switch (findSpellById(effect.spellId)) {
          final spell? => getSpellName(spell, languageCode),
          null => null,
        };

    return Builder(
      builder: (context) {
        final l10n = context.l10n;
        final languageCode = Localizations.localeOf(context).languageCode;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final effect in effects)
              if (nameOf(effect, languageCode) case final name?)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        key: ValueKey('token-effect-${effect.id}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mana,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      key: ValueKey('end-token-effect-${effect.id}'),
                      tooltip: l10n.battleMapEndEffect(name),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      icon: const Icon(Icons.close, size: 15),
                      onPressed: () => controller.perform(
                        RemoveSpellEffects(
                          effect.castId,
                          targetId: effect.targetId,
                        ),
                        by: _gameMaster,
                      ),
                    ),
                  ],
                ),
          ],
        );
      },
    );
  }

  // One that comes from no spell, so that it can be dispelled as they are.
  Future<void> _addMagicalEffect(
    BuildContext context,
    BattleMapToken token,
  ) async {
    final effect = await MagicalEffectDialog.show(context);
    if (effect == null) return;

    controller.perform(
      PutSpellEffects([
        SpellEffect.magical(
          castId: const Uuid().v4(),
          name: effect.name,
          targetId: token.id,
          resistance: effect.resistance,
        ),
      ]),
      by: _gameMaster,
    );
  }

  Widget _tokenRow(AppLocalizations l10n, BattleMapToken token) =>
      AdaptiveDraggable<BattleMapToken>(
        key: ValueKey('drag-token-${token.id}'),
        data: token,
        feedback: DragLabel(token.label),
        child: _tokenTile(l10n, token),
      );

  Widget _tokenTile(AppLocalizations l10n, BattleMapToken token) {
    return ListTile(
      key: ValueKey(token.id),
      dense: true,
      selected: token.id == activeTokenId,
      onTap: () => onActivate(token.id),
      selectedColor: AppColors.foreground,
      selectedTileColor: _markOf(token.kind),
      leading: BattleMapTokenView(
        token: token,
        size: 28,
        mark: BattleMapTokenMark.of(
          token,
          activeTokenId: activeTokenId,
          targetTokenId: targetTokenId,
        ),
      ),
      title: Text(token.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: _spellsOn(token),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // A hero at 0 Health is only dying, so nobody else can tell.
          if (controller.map.canMarkDead(token.id))
            IconButton(
              key: ValueKey('mark-dead-${token.id}'),
              tooltip: l10n.battleMapMarkDead(token.label),
              icon: const Icon(Icons.heart_broken, size: 18),
              onPressed: () =>
                  controller.perform(MarkHeroDead(token.id), by: _gameMaster),
            ),
          Builder(
            builder: (context) => IconButton(
              key: ValueKey('add-magical-effect-${token.id}'),
              tooltip: l10n.magicalEffectAdd,
              icon: const Icon(Icons.auto_awesome, size: 18),
              onPressed: () => _addMagicalEffect(context, token),
            ),
          ),
          IconButton(
            tooltip: l10n.battleMapRemoveToken(token.label),
            icon: const Icon(Icons.close),
            onPressed: () => controller.perform(
              RemoveBattleMapToken(token.id),
              by: _gameMaster,
            ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;

  const _Hint(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(text, style: const TextStyle(color: AppColors.muted)),
    );
  }
}

class _Title extends StatelessWidget {
  final String text;

  const _Title(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.secondary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
