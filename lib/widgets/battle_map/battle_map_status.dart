//lib/widgets/battle_map/battle_map_status.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';
import 'package:da_roller/widgets/battle_map/character_status_card.dart';

// The top left corner of the battle map: how the one who acts is doing, the
// folded attributes column of their sheet under it, and [notes] beside the
// column.
class BattleMapStatus extends StatelessWidget {
  final CharacterStatusCard card;
  final Widget attributes;
  final List<Widget> notes;

  const BattleMapStatus({
    super.key,
    required this.card,
    required this.attributes,
    this.notes = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        card,
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              attributes,
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: notes,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// What a test stands at, such as whose roll it waits for.
class TestNote extends StatelessWidget {
  final String text;

  const TestNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.testRequest),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.foreground, fontSize: 12),
      ),
    );
  }
}
