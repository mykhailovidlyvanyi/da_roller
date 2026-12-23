//lib/widgets/table/game_table_button.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/controllers/game_table_controller.dart';
import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/table/game_table_dialog.dart';

// Opens the table of players: the join form while away, the players while
// seated. Lit while the player sits at a table.
class GameTableButton extends StatelessWidget {
  final GameTableController controller;

  // The name the player goes by at the table.
  final String characterName;

  // Whether they come to it as the game master.
  final bool isGameMaster;

  const GameTableButton({
    super.key,
    required this.controller,
    required this.characterName,
    this.isGameMaster = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isSeated = controller.isSeated;

        return IconButton(
          onPressed: () => GameTableDialog.show(
            context,
            controller: controller,
            characterName: characterName,
            isGameMaster: isGameMaster,
          ),
          icon: Icon(
            isSeated ? Icons.groups : Icons.groups_outlined,
            color: isSeated ? AppColors.otherPlayer : null,
          ),
          tooltip: isSeated ? context.l10n.gameTable : context.l10n.joinTable,
        );
      },
    );
  }
}
