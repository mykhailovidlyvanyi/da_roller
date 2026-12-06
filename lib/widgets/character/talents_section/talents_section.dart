//lib/widgets/character/talents_section/talents_section.dart

import 'package:material_ui/material_ui.dart';

import 'package:da_roller/l10n/l10n.dart';
import 'package:da_roller/data/talents/talents.dart';
import 'package:da_roller/data/l10n/talent/talent_name_translations.dart';

import 'package:da_roller/models/character/character_talent.dart';
import 'package:da_roller/models/talents/talent_level.dart';

import 'package:da_roller/widgets/character/common/placeholder_section.dart';

class TalentsSection extends StatelessWidget {
  final List<CharacterTalent> talents;

  const TalentsSection({super.key, required this.talents});

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;

    if (talents.isEmpty) {
      return PlaceholderSection(text: context.l10n.noTalents);
    }

    final highestLevels = <String, TalentLevel>{};

    for (final characterTalent in talents) {
      final currentLevel = highestLevels[characterTalent.talentId];

      if (currentLevel == null ||
          characterTalent.level.index > currentLevel.index) {
        highestLevels[characterTalent.talentId] = characterTalent.level;
      }
    }

    final talentNameIds = {
      for (final talent in talentData) talent.id: talent.nameId,
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: highestLevels.entries.map((entry) {
        final nameId = talentNameIds[entry.key] ?? entry.key;
        final name = getTalentName(nameId, languageCode);

        final formattedLevel = getTalentLevelName(entry.value, languageCode);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF242424),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF383838)),
          ),
          child: Text(
            '$name: $formattedLevel',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        );
      }).toList(),
    );
  }
}
