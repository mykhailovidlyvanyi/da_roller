//lib/widgets/character/talents_section/talents_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';

import 'package:da_roller/models/character/character_talent.dart';

import 'package:da_roller/widgets/character/common/placeholder_section.dart';
import 'package:da_roller/widgets/character/common/talent_chips.dart';

class TalentsSection extends StatelessWidget {
  final List<CharacterTalent> talents;

  const TalentsSection({super.key, required this.talents});

  @override
  Widget build(BuildContext context) {
    if (talents.isEmpty) {
      return PlaceholderSection(text: context.l10n.noTalents);
    }

    return TalentChips(talents: talents);
  }
}
