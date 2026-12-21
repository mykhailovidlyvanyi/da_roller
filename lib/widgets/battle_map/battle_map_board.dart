//lib/widgets/battle_map/battle_map_board.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/battle_map_controller.dart';
import 'package:da_roller/controllers/npc_roster_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/models/actions/move_allowance.dart';
import 'package:da_roller/models/battle_map/battle_map_action.dart';
import 'package:da_roller/models/battle_map/battle_map_actor.dart';
import 'package:da_roller/models/battle_map/battle_map_token.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/battle_map_gm_panel.dart';
import 'package:da_roller/widgets/battle_map/battle_map_view.dart';

// The battle map with its top bar, shown in place of the hero sheet or of the
// NPCs of the game master, above the dice panel of the screen. A hero puts
// their own token on it and moves it; the game master adds NPCs and moves
// everyone.
class BattleMapBoard extends StatelessWidget {
  final BattleMapController controller;

  // Goes back to the sheet.
  final VoidCallback onClose;

  // The hero who opened the map; null for the game master.
  final String? characterId;
  final String characterName;

  // How the hero is doing, in the top left corner of the field. Null for the
  // game master, who has no character of their own.
  final Widget? status;

  // The buttons of the turn of the hero, under the field on the right. Null
  // for the game master, as NPCs do not follow turns.
  final Widget? turnControls;

  // How far the hero can walk, and what to call with the metres they walked.
  // Null while nobody counts: out of an encounter and for the game master.
  final MoveAllowance? moveAllowance;
  final ValueChanged<int>? onWalked;

  // The NPCs the game master can add; null for a hero.
  final NpcRosterController? roster;

  const BattleMapBoard.hero({
    super.key,
    required this.controller,
    required this.onClose,
    required String this.characterId,
    required this.characterName,
    this.status,
    this.turnControls,
    this.moveAllowance,
    this.onWalked,
  }) : roster = null;

  const BattleMapBoard.gameMaster({
    super.key,
    required this.controller,
    required this.onClose,
    required NpcRosterController this.roster,
  }) : characterId = null,
       characterName = '',
       status = null,
       turnControls = null,
       moveAllowance = null,
       onWalked = null;

  @override
  Widget build(BuildContext context) {
    final characterId = this.characterId;
    final roster = this.roster;
    final actor = characterId == null
        ? const BattleMapActor.gameMaster()
        : BattleMapActor.hero(characterId);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        centerTitle: false,
        leading: BackButton(onPressed: onClose),
        title: Text(context.l10n.battleMap),
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Row(
              children: characterId == null
                  ? _gameMasterActions(context, actor)
                  : [_heroButton(context, characterId, actor)],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (roster != null)
            BattleMapGmPanel(controller: controller, roster: roster),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      BattleMapView(
                        controller: controller,
                        actor: actor,
                        moveAllowance: moveAllowance,
                        onWalked: onWalked,
                      ),
                      if (status case final status?)
                        Positioned(left: 12, top: 8, child: status),
                    ],
                  ),
                ),
                // Beside the field and not over it, so no token is covered.
                if (turnControls case final turnControls?)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: turnControls,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroButton(
    BuildContext context,
    String characterId,
    BattleMapActor actor,
  ) {
    final l10n = context.l10n;
    final token = controller.map.heroToken(characterId);

    if (token != null) {
      return OutlinedButton(
        onPressed: () =>
            controller.perform(RemoveBattleMapToken(token.id), by: actor),
        child: Text(l10n.battleMapLeave),
      );
    }

    final name = characterName.trim();

    return FilledButton(
      onPressed: () => controller.perform(
        AddBattleMapToken(
          kind: BattleMapTokenKind.hero,
          sourceId: characterId,
          name: name.isEmpty ? l10n.unnamedCharacter : name,
        ),
        by: actor,
      ),
      child: Text(l10n.battleMapEnter),
    );
  }

  List<Widget> _gameMasterActions(
    BuildContext context,
    BattleMapActor actor,
  ) => [
    IconButton(
      tooltip: context.l10n.battleMapUndo,
      icon: const Icon(Icons.undo),
      onPressed: controller.canUndo ? () => controller.undo(by: actor) : null,
    ),
    IconButton(
      tooltip: context.l10n.battleMapClear,
      icon: const Icon(Icons.layers_clear_outlined),
      onPressed: controller.map.tokens.isEmpty
          ? null
          : () => controller.perform(const ClearBattleMap(), by: actor),
    ),
  ];
}
