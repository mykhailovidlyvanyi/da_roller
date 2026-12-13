//lib/widgets/character/character_info/character_header.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/theme/app_colors.dart';

import 'package:da_roller/l10n/l10n.dart';

class CharacterHeader extends StatelessWidget {
  const CharacterHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.characterSheet.toUpperCase(),
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 12,
        letterSpacing: 3,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
