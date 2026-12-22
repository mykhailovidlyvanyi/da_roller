//lib/widgets/battle_map/battle_map_gm_panel.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/models/dm/npc.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_token_view.dart';

// Beside the field of the game master: the NPCs to add, each as many times
// as needed, and the tokens on the map to take off. The dice panel rolls for
// the open NPC, so it is marked here and a tap opens another one.
class BattleMapGmPanel extends StatelessWidget {
  static const double width = 260;

  final BattleMapController controller;
  final NpcRosterController roster;

  const BattleMapGmPanel({
    super.key,
    required this.controller,
    required this.roster,
  });

  static const _gameMaster = BattleMapActor.gameMaster();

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
          builder: (context, _) => ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              _Title(l10n.dmTitle),
              if (roster.npcs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    l10n.battleMapNoNpcs,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              for (final (index, npc) in roster.npcs.indexed)
                _npcRow(l10n, npc, index),
              if (controller.map.tokens.isNotEmpty) ...[
                const Divider(color: AppColors.divider),
                _Title(l10n.battleMapTokens),
                for (final token in controller.map.tokens)
                  _tokenRow(l10n, token),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _npcRow(AppLocalizations l10n, Npc npc, int index) {
    final name = npc.name.trim().isEmpty ? l10n.npcUnnamed : npc.name.trim();

    return ListTile(
      dense: true,
      selected: index == roster.selectedIndex,
      selectedColor: AppColors.selected,
      onTap: () => roster.select(index),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        tooltip: l10n.battleMapAddNpc(name),
        icon: const Icon(Icons.add, color: AppColors.action),
        onPressed: () => controller.perform(
          AddBattleMapToken(
            kind: BattleMapTokenKind.npc,
            sourceId: npc.id,
            name: name,
            health: npc.character.combat.currentHealth,
            maxHealth: npc.character.combat.maxHealth,
          ),
          by: _gameMaster,
        ),
      ),
    );
  }

  Widget _tokenRow(AppLocalizations l10n, BattleMapToken token) {
    return ListTile(
      key: ValueKey(token.id),
      dense: true,
      leading: BattleMapTokenView(token: token, size: 28),
      title: Text(token.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        tooltip: l10n.battleMapRemoveToken(token.label),
        icon: const Icon(Icons.close),
        onPressed: () =>
            controller.perform(RemoveBattleMapToken(token.id), by: _gameMaster),
      ),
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
